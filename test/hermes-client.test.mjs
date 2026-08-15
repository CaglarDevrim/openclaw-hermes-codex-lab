import test from "node:test";
import assert from "node:assert/strict";
import { getHermesConfig } from "../src/hermes-client.mjs";

test("uses a loopback Hermes URL by default", () => {
  assert.deepEqual(getHermesConfig({}), {
    baseUrl: "http://127.0.0.1:8642",
    apiKey: "",
  });
});

test("normalizes a configured Hermes URL", () => {
  assert.deepEqual(
    getHermesConfig({
      HERMES_API_URL: "http://127.0.0.1:9000/",
      HERMES_API_KEY: "test-only",
    }),
    {
      baseUrl: "http://127.0.0.1:9000",
      apiKey: "test-only",
    },
  );
});
