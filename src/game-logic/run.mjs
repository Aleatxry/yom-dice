// ตัวเล่นรอบเกมฉบับ JS: ใช้ทั้งทำบอททดสอบและ "เล่นซ้ำ" จากบันทึกการเล่น (actions) เพื่อตรวจคะแนนฝั่ง backend
// ลำดับการเรียก RNG (GML ต้องทำเหมือนกัน):
//   เริ่มมือ = สุ่ม 5 ก้านเรียง 0..4 · เขย่าใหม่ = สุ่มเฉพาะก้านที่ไม่ค้าง เรียง 0..4
//   ผ่านด่านที่ 5 หรือบอสของขุม (ยกเว้นบอสขุม 8) = rollPlainDrop (1–2 ครั้ง) ก่อนสุ่ม 5 ก้านของมือแรกในด่านถัดไป
// 1 ขุม = 10 ด่าน (9 ธรรมดา + บอส) รวม 80 ด่าน "stage" ที่รายงานออกไปคือเลขขุม 1..8
// รูปแบบ actions: เขย่าใหม่ = มาสก์ก้านที่ค้างไว้ (0–31, บิต 0 = ก้านที่ 1) · ตีมือ = 32
import { RULES, STAGES_PER_HELL, scoreHand, stageParams, stageInfo, dropRollAfter, rollPlainDrop } from "./rules.mjs";
import { makeRng } from "./rng.mjs";

export const PLAY = 32;

export function createRun(seed) {
  const rng = makeRng(seed);
  const s = { relics: [], hell: 0, k: 0, runScore: 0, stageScore: 0, over: false, result: null, sticks: [], handsLeft: 0, shakesLeft: 0, maxHold: 5, drops: [] };
  const roll5 = () => { s.sticks = [0, 1, 2, 3, 4].map(() => rng.stick()); };
  const beginStage = () => {
    const p = stageParams(s.hell, s.k, s.relics);
    s.handsLeft = p.hands; s.shakesLeft = p.shakes; s.maxHold = p.maxHold; s.stageScore = 0;
  };
  beginStage(); roll5();
  const nextHand = () => { const p = stageParams(s.hell, s.k, s.relics); s.shakesLeft = p.shakes; roll5(); };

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
      const info = stageInfo(s.hell, s.k);
      const r = scoreHand(s.sticks, info.enemy.effects, s.relics, s.handsLeft === 1);
      s.stageScore += r.total; s.runScore += r.total; s.handsLeft--;
      if (s.stageScore >= info.target) {
        if (s.hell === RULES.hells.length - 1 && s.k === STAGES_PER_HELL - 1) { s.over = true; s.result = "win"; return r; }
        if (dropRollAfter(s.hell, s.k)) {
          const drop = rollPlainDrop(rng, s.hell + 1);
          if (drop && s.relics.length < RULES.maxRelics) { s.relics.push(drop); s.drops.push({ stage: s.hell + 1, relic: drop }); }
        }
        if (++s.k === STAGES_PER_HELL) { s.k = 0; s.hell++; }
        beginStage(); roll5();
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
