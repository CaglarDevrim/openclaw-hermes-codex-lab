# OpenClaw + Hermes + Codex Lab

An isolated, local-first learning project that demonstrates a three-role agent architecture:

- **OpenClaw** is the communication gateway. It receives Telegram messages and returns results.
- **Hermes Agent** is the orchestrator. It plans work, keeps task context, and chooses tools.
- **Codex** is the coding specialist. Hermes delegates repository work to it with limited permissions.

This repository is intentionally separate from any production or BEADS workspace.

## Architecture

```mermaid
flowchart TD
    U["User on Telegram"] --> O["OpenClaw lab gateway\n127.0.0.1:19789"]
    O --> H["Hermes Agent API\n127.0.0.1:8642"]
    H --> T["Local support-ticket tool"]
    H --> C["Codex coding executor"]
    C --> R["Allowed Git repository"]
    T --> H
    C --> H
    H --> O
    O --> U
```

## Why three components?

They solve different problems. OpenClaw keeps messaging channels out of the orchestration logic. Hermes owns planning and memory. Codex receives only coding tasks and works inside an explicitly allowed Git repository. Clear ownership prevents three general-purpose agents from competing for the same job.

## Working vertical slices

The Telegram vertical slice is verified end to end. A private Telegram message reached the isolated OpenClaw gateway, Hermes selected the deterministic support-ticket MCP tool, and the evidence-backed result returned through the bot. Direct messages are restricted to an explicit numeric user allowlist, and group access is disabled.

The coding demo is verified end to end: Hermes selected its Codex skill, delegated a narrowly scoped repository change with `workspace-write`, checked the resulting diff, and reran the repository test command. Codex changed only the two allowed sample files, and all 12 tests passed.

## Security baseline

- Separate OpenClaw profile and state directory
- Loopback-only gateways and APIs
- Secrets kept out of Git
- Telegram user allowlist
- Read-only Codex by default
- Workspace-write only for approved coding tasks
- Human approval for external communication, deletion, deployment, and spending

## Local setup helpers

`scripts/configure-hermes-api.ps1` generates a high-entropy local API secret,
stores the Hermes copy outside this repository, and exposes only a user-level
environment variable for local clients. The script never prints the secret.

After the first Telegram pairing, `scripts/lock-telegram-to-user.ps1` replaces
pairing mode with a numeric user allowlist. It accepts the user ID as a runtime
parameter and does not store it in the repository.

See [docs/LEARNING_GUIDE_TR.md](docs/LEARNING_GUIDE_TR.md) for the guided learning path.
