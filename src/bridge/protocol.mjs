// โปรโตคอลสะพานเว็บ ↔ เกม เวอร์ชัน 1 ไม่ผูกกับกติกา (รายละเอียดการเล่นอยู่ใน actions แบบทึบ)
export const PROTOCOL = 1;

const isInt = (n) => Number.isInteger(n);
const isRunId = (s) => typeof s === "string" && /^0x[0-9a-fA-F]{64}$/.test(s);
const DIFFICULTIES = ["easy", "normal", "hard", "infinite"];

// เว็บ → เกม: เริ่มรอบ
export function makeInit({ runId, seed, difficulty, owned }) {
  return { yom: 1, type: "init", runId, seed, difficulty, owned };
}

// เว็บ → เกม: บอกสถานะ wallet (address เป็น null ถ้ายังไม่ล็อกอิน)
export function makeWallet(address) {
  return { yom: 1, type: "wallet", address: address ?? null };
}

// ตรวจข้อความที่ได้รับ คืน { ok: true, msg } หรือ { ok: false, error }
export function parseGameMessage(data) {
  if (!data || typeof data !== "object" || data.yom !== 1) return { ok: false, error: "not-yom" };
  const m = data;
  const bad = (error) => ({ ok: false, error });
  switch (m.type) {
    case "ready":
      return { ok: true, msg: { type: "ready" } };
    case "login": // เกมขอให้เว็บเปิดหน้าล็อกอิน
      return { ok: true, msg: { type: "login" } };
    case "start": // เกมขอเริ่มรอบ เว็บจะตอบด้วย init
      if (!["easy", "normal", "hard", "infinite"].includes(m.difficulty)) return bad("bad-start");
      return { ok: true, msg: { type: "start", difficulty: m.difficulty } };
    case "stage":
      if (!isRunId(m.runId) || !isInt(m.stage) || m.stage < 1 || m.stage > 8 || !isInt(m.score) || m.score < 0)
        return bad("bad-stage");
      return { ok: true, msg: { type: "stage", runId: m.runId, stage: m.stage, score: m.score } };
    case "end":
      if (!isRunId(m.runId) || !["win", "lose"].includes(m.result)) return bad("bad-end");
      if (!isInt(m.seed) || !isInt(m.score) || m.score < 0 || !isInt(m.stage)) return bad("bad-end");
      if (!Array.isArray(m.actions) || m.actions.length > 5000 || !m.actions.every(isInt)) return bad("bad-actions");
      return { ok: true, msg: { type: "end", runId: m.runId, result: m.result, seed: m.seed, stage: m.stage, score: m.score, actions: m.actions } };
    default:
      return bad("unknown-type");
  }
}

export function validInit(m) {
  return isRunId(m.runId) && isInt(m.seed) && DIFFICULTIES.includes(m.difficulty) &&
    Array.isArray(m.owned) && m.owned.every((n) => isInt(n) && n >= 1 && n <= 10);
}
