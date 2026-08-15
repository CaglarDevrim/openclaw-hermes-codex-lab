import { pathToFileURL } from "node:url";

const DEFAULT_BASE_URL = "http://127.0.0.1:8642";

export function getHermesConfig(env = process.env) {
  return {
    baseUrl: (env.HERMES_API_URL || DEFAULT_BASE_URL).replace(/\/$/, ""),
    apiKey: env.HERMES_API_KEY || "",
  };
}

export async function getHermesHealth(config = getHermesConfig()) {
  const response = await fetch(`${config.baseUrl}/health`);
  if (!response.ok) {
    throw new Error(`Hermes health check failed with HTTP ${response.status}`);
  }
  return response.json();
}

export async function askHermes(input, options = {}) {
  const config = options.config || getHermesConfig();
  if (!config.apiKey) {
    throw new Error("HERMES_API_KEY is required.");
  }

  const response = await fetch(`${config.baseUrl}/v1/responses`, {
    method: "POST",
    headers: {
      Authorization: `Bearer ${config.apiKey}`,
      "Content-Type": "application/json",
    },
    body: JSON.stringify({
      model: "hermes-agent",
      input,
      instructions:
        options.instructions ||
        "You are the orchestrator for a local learning lab. Explain tool choices briefly.",
      store: options.store ?? true,
      conversation: options.conversation || "openclaw-hermes-codex-lab",
    }),
  });

  if (!response.ok) {
    const detail = await response.text();
    throw new Error(`Hermes request failed with HTTP ${response.status}: ${detail}`);
  }

  return response.json();
}

function extractOutputText(payload) {
  return (payload.output || [])
    .filter((item) => item.type === "message")
    .flatMap((item) => item.content || [])
    .filter((item) => item.type === "output_text")
    .map((item) => item.text)
    .join("\n");
}

async function main() {
  const command = process.argv[2];
  if (command === "health") {
    console.log(JSON.stringify(await getHermesHealth(), null, 2));
    return;
  }

  if (command === "ask" || command === "ask-json") {
    const input = process.argv.slice(3).join(" ").trim();
    if (!input) {
      throw new Error('Usage: npm run hermes:ask -- "your request"');
    }
    const payload = await askHermes(input, {
      conversation:
        process.env.HERMES_CONVERSATION || "openclaw-hermes-codex-lab",
    });
    console.log(
      command === "ask-json"
        ? JSON.stringify(payload, null, 2)
        : extractOutputText(payload) || JSON.stringify(payload, null, 2),
    );
    return;
  }

  throw new Error(
    "Usage: node src/hermes-client.mjs <health|ask|ask-json> [message]",
  );
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  main().catch((error) => {
    console.error(error.message);
    process.exitCode = 1;
  });
}
