import test from "node:test";
import assert from "node:assert/strict";
import { makeInit, makeWallet, parseGameMessage, validInit } from "./protocol.mjs";

const runId = "0x" + "ab".repeat(32);

test("init message is valid", () => {
  const m = makeInit({ runId, seed: 4821, difficulty: "normal", owned: [1, 6] });
  assert.equal(m.yom, 1);
  assert.ok(validInit(m));
});
test("init rejects bad difficulty / charm id", () => {
  assert.ok(!validInit({ runId, seed: 1, difficulty: "x", owned: [] }));
  assert.ok(!validInit({ runId, seed: 1, difficulty: "easy", owned: [11] }));
});
test("end message accepted", () => {
  const r = parseGameMessage({ yom: 1, type: "end", runId, result: "win", seed: 4821, stage: 8, score: 2980, actions: [6, 3, 0] });
  assert.ok(r.ok);
});
test("rejects foreign and malformed messages", () => {
  assert.equal(parseGameMessage({ type: "end" }).error, "not-yom");
  assert.equal(parseGameMessage({ yom: 1, type: "stage", runId, stage: 9, score: 1 }).error, "bad-stage");
  assert.equal(parseGameMessage({ yom: 1, type: "end", runId, result: "win", seed: 1, stage: 1, score: 1, actions: [1.5] }).error, "bad-actions");
  assert.equal(parseGameMessage({ yom: 1, type: "nope" }).error, "unknown-type");
});

test("login / start / wallet messages", () => {
  assert.ok(parseGameMessage({ yom: 1, type: "login" }).ok);
  assert.ok(parseGameMessage({ yom: 1, type: "start", difficulty: "hard" }).ok);
  assert.equal(parseGameMessage({ yom: 1, type: "start", difficulty: "x" }).error, "bad-start");
  assert.deepEqual(makeWallet(null), { yom: 1, type: "wallet", address: null });
});
