// ออก seed + runId แบบไม่ต้องมีฐานข้อมูล: runId = HMAC-SHA256 ของ (ผู้เล่น, seed, ความยาก, เวลาออก)
// ไคลเอนต์เลือก seed เองไม่ได้ เพราะ backend คำนวณ HMAC ซ้ำตอน claim แล้วเทียบ
// ใช้ซ้ำไม่ได้เพราะ contract กันด้วย claimed[runId]
import { createHmac, randomInt, timingSafeEqual } from "node:crypto";

export const DIFFICULTIES = ["easy", "normal", "hard", "infinite"];
export const MAX_AGE_MS = 60 * 60 * 1000; // หนึ่งรอบต้องจบภายใน 1 ชั่วโมง

const ADDR = /^0x[0-9a-fA-F]{40}$/;

function mac(secret, player, seed, difficulty, issuedAt) {
  return createHmac("sha256", secret)
    .update(`${player.toLowerCase()}|${seed}|${difficulty}|${issuedAt}`)
    .digest();
}

export function issueRun({ secret, player, difficulty, now = Date.now(), seed }) {
  if (!secret || secret.length < 16) throw new Error("secret-too-short");
  if (!ADDR.test(player)) throw new Error("bad-player");
  if (!DIFFICULTIES.includes(difficulty)) throw new Error("bad-difficulty");
  const s = seed ?? randomInt(1, 2 ** 32); // xorshift32 ห้าม seed = 0
  const runId = "0x" + mac(secret, player, s, difficulty, now).toString("hex");
  return { runId, seed: s, difficulty, issuedAt: now };
}

// คืน true ถ้า runId นี้ออกโดยเราจริงให้ผู้เล่นคนนี้ และยังไม่หมดอายุ
export function verifyRun({ secret, player, runId, seed, difficulty, issuedAt, now = Date.now() }) {
  if (!ADDR.test(player) || !DIFFICULTIES.includes(difficulty)) return false;
  if (!Number.isInteger(seed) || seed < 1 || seed >= 2 ** 32) return false;
  if (!Number.isInteger(issuedAt) || issuedAt > now || now - issuedAt > MAX_AGE_MS) return false;
  if (typeof runId !== "string" || !/^0x[0-9a-f]{64}$/.test(runId)) return false;
  const want = mac(secret, player, seed, difficulty, issuedAt);
  return timingSafeEqual(want, Buffer.from(runId.slice(2), "hex"));
}
