// ตัวเล่นรอบเกมฉบับ JS: ใช้ทั้งทำบอททดสอบและ "เล่นซ้ำ" จากบันทึกการเล่น (actions) เพื่อตรวจคะแนนฝั่ง backend
// ลำดับการเรียก RNG (GML ต้องทำเหมือนกัน):
//   เริ่มมือ = สุ่ม 5 ก้านเรียง 0..4 · เขย่าใหม่ = สุ่มเฉพาะก้านที่ไม่ค้าง เรียง 0..4
//   ผ่านขุม 1..7 = rollPlainDrop (1–2 ครั้ง) ก่อนสุ่ม 5 ก้านของมือแรกในขุมถัดไป
// รูปแบบ actions: เขย่าใหม่ = มาสก์ก้านที่ค้างไว้ (0–31, บิต 0 = ก้านที่ 1) · ตีมือ = 32
import { RULES, scoreHand, stageParams, rollPlainDrop } from "./rules.mjs";
import { makeRng } from "./rng.mjs";

export const PLAY = 32;

export function createRun(seed) {
  const rng = makeRng(seed);
  const s = { relics: [], hell: 0, runScore: 0, stageScore: 0, over: false, result: null, sticks: [], handsLeft: 0, shakesLeft: 0, maxHold: 5, drops: [] };
  const roll5 = () => { s.sticks = [0, 1, 2, 3, 4].map(() => rng.stick()); };
  const beginStage = () => {
    const p = stageParams(s.hell, s.relics);
    s.handsLeft = p.hands; s.shakesLeft = p.shakes; s.maxHold = p.maxHold; s.stageScore = 0;
  };
  beginStage(); roll5();
  const nextHand = () => { const p = stageParams(s.hell, s.relics); s.shakesLeft = p.shakes; roll5(); };

  return {
    state: s,
    reroll(mask) {
      if (s.over) throw new Error("run-over");
      if (!Number.isInteger(mask) || mask < 0 || mask > 31) throw new Error("bad-mask");
      const held = [0, 1, 2, 3, 4].filter((i) => mask & (1 << i)).length;
      if (s.shakesLeft <= 0) throw new Error("no-shakes");
      if (held > s.maxHold) throw new Error("hold-limit");
      if (held === 5) throw new Error("nothing-to-shake");
      s.shakesLeft--;
      for (let i = 0; i < 5; i++) if (!(mask & (1 << i))) s.sticks[i] = rng.stick();
    },
    play() {
      if (s.over) throw new Error("run-over");
      const enemy = RULES.hells[s.hell].enemy.effects;
      const r = scoreHand(s.sticks, enemy, s.relics, s.handsLeft === 1);
      s.stageScore += r.total; s.runScore += r.total; s.handsLeft--;
      if (s.stageScore >= RULES.hells[s.hell].target) {
        if (s.hell === 7) { s.over = true; s.result = "win"; return r; }
        const drop = rollPlainDrop(rng, s.hell + 1);
        if (drop && s.relics.length < RULES.maxRelics) { s.relics.push(drop); s.drops.push({ stage: s.hell + 1, relic: drop }); }
        s.hell++; beginStage(); roll5();
      } else if (s.handsLeft <= 0) { s.over = true; s.result = "lose"; }
      else nextHand();
      return r;
    },
  };
}

// เล่นซ้ำจากบันทึก คืน { ok:true, result, stage, score } หรือ { ok:false, error }
export function replayRun(seed, actions) {
  try {
    const run = createRun(seed);
    let i = 0;
    for (; i < actions.length && !run.state.over; i++) {
      if (actions[i] === PLAY) run.play(); else run.reroll(actions[i]);
    }
    if (!run.state.over) return { ok: false, error: "incomplete" };
    if (i !== actions.length) return { ok: false, error: "extra-actions" };
    return { ok: true, result: run.state.result, stage: run.state.hell + 1, score: run.state.runScore };
  } catch (e) { return { ok: false, error: String(e.message) }; }
}
