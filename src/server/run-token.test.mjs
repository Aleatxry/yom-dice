import test from "node:test";
import assert from "node:assert/strict";
import { issueRun, verifyRun, MAX_AGE_MS } from "./run-token.mjs";
import { createRunGuard } from "../bridge/guard.mjs";

const secret = "test-secret-not-real-0123456789";
const player = "0x" + "11".repeat(20);
const other = "0x" + "22".repeat(20);

test("issued run verifies", () => {
  const r = issueRun({ secret, player, difficulty: "hard" });
  assert.ok(r.seed >= 1 && r.seed < 2 ** 32);
  assert.ok(verifyRun({ secret, player, ...r }));
});
test("rejects other player, tampered seed/difficulty, wrong secret", () => {
  const r = issueRun({ secret, player, difficulty: "easy", seed: 4821 });
  assert.ok(!verifyRun({ secret, player: other, ...r }));
  assert.ok(!verifyRun({ secret, player, ...r, seed: 4822 }));
  assert.ok(!verifyRun({ secret, player, ...r, difficulty: "hard" }));
  assert.ok(!verifyRun({ secret: "another-secret-0123456789", player, ...r }));
});
test("rejects expired and future-dated runs", () => {
  const r = issueRun({ secret, player, difficulty: "normal", now: 1_000_000 });
  assert.ok(verifyRun({ secret, player, ...r, now: 1_000_000 + MAX_AGE_MS }));
  assert.ok(!verifyRun({ secret, player, ...r, now: 1_000_001 + MAX_AGE_MS }));
  assert.ok(!verifyRun({ secret, player, ...r, now: 999_999 }));
});
test("bad inputs throw", () => {
  assert.throws(() => issueRun({ secret, player: "nope", difficulty: "easy" }));
  assert.throws(() => issueRun({ secret, player, difficulty: "x" }));
  assert.throws(() => issueRun({ secret: "short", player, difficulty: "easy" }));
});
test("guard accepts end once, only for issued runIds", () => {
  const g = createRunGuard();
  g.issue("0xa");
  assert.ok(g.acceptStage("0xa"));
  assert.ok(!g.acceptEnd("0xb"));
  assert.ok(g.acceptEnd("0xa"));
  assert.ok(!g.acceptEnd("0xa"));
  assert.ok(!g.acceptStage("0xa"));
});
