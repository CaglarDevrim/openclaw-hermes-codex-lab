# Architecture Decisions

## ADR-001: Strict role boundaries

**Decision:** OpenClaw handles channels and approvals, Hermes handles orchestration and memory, and Codex handles code changes.

**Reason:** OpenClaw and Hermes both offer tools, sessions, memory, and gateways. Restricting each component to one primary responsibility reduces loops, duplicate memory, and unclear failure ownership.

## ADR-002: Local-first deployment

**Decision:** Run all services on loopback during learning.

**Reason:** A VPS is not required to understand the architecture. Local services are free, easier to inspect, and limit the exposed attack surface. Deployment can be added after the vertical slice is reliable.

## ADR-003: Hermes API boundary

**Decision:** Use Hermes' OpenAI-compatible local API as the boundary between OpenClaw and Hermes.

**Reason:** The HTTP boundary is observable and replaceable. It also keeps Telegram-specific code out of Hermes and Hermes internals out of OpenClaw.

## ADR-004: Codex delegation starts with codex exec

**Decision:** Use non-interactive `codex exec` before adopting the Codex SDK or app-server.

**Reason:** It is the smallest official automation surface, supports explicit sandbox modes, and returns machine-readable output. The SDK becomes useful when thread lifecycle and streamed events are required.

## ADR-005: OpenClaw does not expose its tools to Hermes

**Decision:** The Hermes provider is declared with `compat.supportsTools: false`.

**Reason:** Hermes executes its own tools and Codex delegation server-side. Sending OpenClaw's tool catalog as well would blur ownership and could produce nested or duplicate tool calls.

## Trust boundaries

| Boundary | Allowed by default | Needs approval |
| --- | --- | --- |
| Telegram to OpenClaw | Allowlisted user messages | New users or groups |
| OpenClaw to Hermes | Local authenticated requests | Non-local endpoint |
| Hermes local tools | Read project files, classify requests | External side effects |
| Hermes to Codex | Read-only repository analysis | Workspace writes |
| Codex to Git | Local diff and tests | Commit, push, PR |
| Any agent | None | Delete, deploy, send email, spend money |
