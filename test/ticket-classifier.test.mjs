import test from "node:test";
import assert from "node:assert/strict";
import { classifyTicket } from "../src/ticket-classifier.mjs";

test("routes an authentication blocker with explicit evidence", () => {
  const result = classifyTicket("Acil, giriş yapamıyorum ve doğrulama ekranı açılmıyor.");

  assert.equal(result.category, "authentication");
  assert.equal(result.urgency, "high");
  assert.equal(result.routingTarget, "identity-support");
  assert.deepEqual(result.evidence, ["giriş yapamıyorum", "giriş", "doğrulama", "acil"]);
  assert.equal(result.requiresHumanApproval, false);
});

test("requires human approval for a security incident", () => {
  const result = classifyTicket("Tüm kullanıcılar etkilendi, veri sızıntısı olabilir.");

  assert.equal(result.category, "security");
  assert.equal(result.urgency, "critical");
  assert.equal(result.routingTarget, "security-review");
  assert.equal(result.requiresHumanApproval, true);
  assert.ok(result.evidence.includes("veri sızıntısı"));
  assert.ok(result.evidence.includes("tüm kullanıcılar"));
});

test("uses a safe general fallback without invented evidence", () => {
  const result = classifyTicket("Profil fotoğrafını nasıl değiştirebilirim?");

  assert.equal(result.category, "general");
  assert.equal(result.urgency, "low");
  assert.deepEqual(result.evidence, []);
  assert.equal(result.confidence, 0.55);
});

test("rejects empty and oversized requests", () => {
  assert.throws(() => classifyTicket("   "), /non-empty/);
  assert.throws(() => classifyTicket("x".repeat(4001)), /4000/);
});
