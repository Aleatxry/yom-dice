import test from "node:test";
import assert from "node:assert/strict";
import { issueRun } from "./run-token.mjs";
import { createRun, PLAY } from "../game-logic/run.mjs";

process.env.RUN_SECRET = "test-secret-not-real-0123456789";
process.env.SIGNER_PRIVATE_KEY = "0x" + "11".repeat(32); // คีย์ทดสอบเท่านั้น
process.env.CHARMS_ADDRESS = "0x" + "cd".repeat(20);
process.env.CHAIN_ID = "25925";
delete process.env.RELAYER_PRIVATE_KEY;
const { default: handler } = await import("../../api/claim.mjs");

const player = "0x" + "22".repeat(20);
const call = async (body) => {
  let code = 0, json;
  await handler({ method: "POST", body }, { status(c) { code = c; return this; }, json(j) { json = j; return this; } });
  return { code, json };
};
// เล่นรอบจริงด้วยตัวเล่น JS (ตีมืออย่างเดียว) แล้วเตรียมคำขอ claim
function makeClaim(difficulty = "normal") {
  const tok = issueRun({ secret: process.env.RUN_SECRET, player, difficulty });
  const run = createRun(tok.seed), actions = [];
  while (!run.state.over) { run.play(); actions.push(PLAY); }
  return { player, ...tok, result: run.state.result, stage: run.state.hell + 1, score: run.state.runScore, actions };
}

test("honest run is verified and gets signed drops for cleared hells", async () => {
  let c;
  do { c = makeClaim(); } while (c.stage < 3); // หารอบที่ผ่านอย่างน้อย 2 ขุม
  const r = await call(c);
  assert.equal(r.code, 200); assert.equal(r.json.verified, true);
  for (const d of r.json.drops) { assert.ok(d.signature.startsWith("0x")); assert.ok(d.stage < c.stage || c.result === "win"); }
});
test("inflated score is rejected", async () => {
  const c = makeClaim();
  const r = await call({ ...c, score: c.score + 1 });
  assert.equal(r.code, 400); assert.equal(r.json.error, "replay-mismatch");
});
test("wrong stage / result is rejected", async () => {
  const c = makeClaim();
  assert.equal((await call({ ...c, stage: c.stage === 8 ? 7 : 8, result: "lose" })).json.error?.startsWith("replay") || (await call({ ...c, result: c.result === "win" ? "lose" : "win" })).code === 400, true);
});
test("tampered actions are rejected", async () => {
  const c = makeClaim();
  const r = await call({ ...c, actions: [...c.actions, PLAY] });
  assert.equal(r.code, 400); assert.match(r.json.error, /^replay-invalid/);
});
test("run token for another seed is rejected", async () => {
  const c = makeClaim();
  const r = await call({ ...c, seed: c.seed === 1 ? 2 : c.seed - 1 });
  assert.equal(r.code, 400); assert.equal(r.json.error, "bad-run");
});
