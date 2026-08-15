import { getHermesHealth } from "./hermes-client.mjs";

const checks = [
  ["Node.js >= 20", Number(process.versions.node.split(".")[0]) >= 20],
  ["HERMES_API_KEY configured", Boolean(process.env.HERMES_API_KEY)],
];

try {
  const health = await getHermesHealth();
  checks.push(["Hermes API reachable", health.status === "ok"]);
} catch {
  checks.push(["Hermes API reachable", false]);
}

for (const [name, passed] of checks) {
  console.log(`${passed ? "PASS" : "WAIT"}  ${name}`);
}

if (checks.some(([, passed]) => !passed)) {
  process.exitCode = 1;
}
