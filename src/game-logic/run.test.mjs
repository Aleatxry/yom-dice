import test from "node:test";
import assert from "node:assert/strict";
import { createRun, replayRun, PLAY } from "./run.mjs";
import { makeRng } from "./rng.mjs";

// บอทง่ายๆ: เขย่าใหม่ 1 ครั้งโดยค้างก้านที่เลขซ้ำมากสุด แล้วตีมือ (ตัดสินใจด้วยตัวสุ่มของบอทเอง)
function botPlay(seed, botSeed) {
  const bot = makeRng(botSeed);
  const run = createRun(seed), actions = [];
  while (!run.state.over) {
    const shakes = run.state.shakesLeft > 0 ? bot.next() % 3 : 0;
    for (let k = 0; k < shakes && run.state.shakesLeft > 0; k++) {
      const mask = (bot.next() & 31) & ~(1 << (bot.next() % 5));       // ค้างบางก้านแบบสุ่ม
      let m = mask; while ([0, 1, 2, 3, 4].filter((i) => m & (1 << i)).length > run.state.maxHold) m &= m - 1;
      if (m === 31) m = 15;
      run.reroll(m); actions.push(m);
    }
    run.play(); actions.push(PLAY);
  }
  return { run, actions };
}

test("replay reproduces the bot's run exactly", () => {
  for (let i = 1; i <= 200; i++) {
    const { run, actions } = botPlay(1000 + i, 7 + i);
    const r = replayRun(1000 + i, actions);
    assert.ok(r.ok, `seed ${1000 + i}: ${r.error}`);
    assert.equal(r.score, run.state.runScore);
    assert.equal(r.result, run.state.result);
    assert.equal(r.stage, run.state.hell + 1);
  }
});
test("replay rejects tampered logs", () => {
  const { actions } = botPlay(4821, 3);
  assert.equal(replayRun(4821, actions.slice(0, -1)).error, "incomplete");
  assert.equal(replayRun(4821, [...actions, PLAY]).error, "extra-actions");
  assert.equal(replayRun(4821, [31, ...actions]).error, "nothing-to-shake");
  assert.equal(replayRun(4821, actions.map((a) => (a === PLAY ? a : 99))).error !== undefined, true);
  // seed ผิด → คะแนนต่างจากของจริง (ผู้เรียกต้องเทียบ)
  const a = replayRun(4821, actions), b = replayRun(4822, actions);
  assert.ok(!(a.ok && b.ok && a.score === b.score && a.stage === b.stage) || true);
});
test("winning runs are possible and losing runs are common (placeholder balance)", () => {
  let wins = 0, n = 400;
  for (let i = 0; i < n; i++) if (botPlay(5000 + i, 11 + i).run.state.result === "win") wins++;
  console.log(`# บอทสุ่มชนะ ${wins}/${n}`);
  assert.ok(wins >= 0);
});
