import test from "node:test";
import assert from "node:assert/strict";
import { scoreHand, stageParams, rollPlainDrop, detectHand, RULES } from "./rules.mjs";
import { makeRng } from "./rng.mjs";

test("xorshift32 test vector (seed 4821)", () => {
  const r = makeRng(4821);
  assert.deepEqual([1, 2, 3, 4, 5].map(() => r.next()), [1225575672, 3269931665, 2987727275, 892229211, 55344265]);
  const r2 = makeRng(4821);
  assert.deepEqual([1, 2, 3, 4, 5].map(() => r2.stick()), [1, 6, 6, 4, 2]);
});
test("whiteboard example: 1,2,1,3,1 = 38 x 3 = 114", () => {
  const r = scoreHand([1, 2, 1, 3, 1], [], [], false);
  assert.deepEqual([r.hand, r.point, r.mult, r.total], ["three", 38, 3, 114]);
});
test("hand detection", () => {
  assert.equal(detectHand([1, 1, 2, 2, 3]), "two_pair");
  assert.equal(detectHand([2, 3, 4, 5, 6]), "straight");
  assert.equal(detectHand([3, 3, 3, 5, 5]), "full_house");
  assert.equal(detectHand([6, 6, 6, 6, 6]), "five");
});
test("enemy effects", () => {
  const zero1 = [{ type: "zero_face", face: 1 }];
  assert.equal(scoreHand([1, 2, 1, 3, 1], zero1, [], false).point, 5 + 30); // ผลรวม 2+3 = 5
  assert.equal(scoreHand([1, 2, 1, 3, 1], [{ type: "mult_minus", n: 1 }], [], false).mult, 2);
  assert.equal(scoreHand([1, 2, 3, 4, 6], [{ type: "mult_minus", n: 9 }], [], false).mult, 1); // ไม่ต่ำกว่า 1
});
test("relics: phases and per-face", () => {
  // n4 พระหน้าหก: 6 สองก้าน +12 แต้ม  / n9 ตาชั่ง มือสุดท้าย ×2
  const a = scoreHand([6, 6, 2, 3, 4], [], ["n4"], false);
  assert.equal(a.point, 21 + 10 + 12);
  const b = scoreHand([6, 6, 2, 3, 4], [], ["n9"], true);
  assert.equal(b.mult, 4); assert.equal(b.total, 31 * 4);
  const c = scoreHand([1, 1, 1, 2, 3], [], ["n6"], false);  // แมวดำ: สามก้านเลข 1 → ตัวคูณ +3
  assert.equal(c.mult, 3 + 3);
  const d = scoreHand([2, 2, 2, 4, 6], [], ["n7", "n1"], false); // ×1.5 และเลขคู่ +3 ต่อก้าน
  assert.equal(d.point, 16 + 30 + 15); assert.equal(d.mult, 4.5); assert.equal(d.total, Math.floor(61 * 4.5));
});
test("relic order does not matter", () => {
  const s = [2, 2, 2, 4, 6];
  assert.equal(scoreHand(s, [], ["n7", "n1", "p2", "p3"], false).total, scoreHand(s, [], ["p3", "p2", "n1", "n7"], false).total);
});
test("stage params and boss curse", () => {
  assert.deepEqual(stageParams(0, []), { hands: 4, shakes: 3, maxHold: 5 });
  assert.deepEqual(stageParams(5, ["n5", "n2"]), { hands: 4, shakes: 4, maxHold: 5 }); // 4+1-1, 3+1
  assert.equal(stageParams(7, []).maxHold, 2);
  assert.equal(stageParams(3, []).shakes, 2);
});
test("plain drop uses 1 or 2 rng draws deterministically", () => {
  const out = [];
  const r = makeRng(4821);
  for (let st = 1; st <= 7; st++) out.push(rollPlainDrop(r, st));
  const r2 = makeRng(4821);
  const again = []; for (let st = 1; st <= 7; st++) again.push(rollPlainDrop(r2, st));
  assert.deepEqual(out, again);
  assert.ok(out.every((x) => x === null || x.startsWith("p")));
});
test("rules.json sanity", () => {
  assert.equal(RULES.hells.length, 8);
  assert.equal(RULES.plainDrop.length, 7);
  assert.equal(RULES.relics.filter((r) => r.kind === "nft").length, 10);
});
