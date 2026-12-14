// กติกาเกมฉบับ JS (แหล่งจริงของ backend สำหรับเล่นซ้ำตรวจคะแนน) ต้องให้ผลตรงกับ scr_yom_score.gml
// ลำดับคิดแต้ม: แต้ม = ผลรวมไม้(ยกเว้นหน้าที่ศัตรูทำให้เป็น 0) + แต้มฐานมือ + โบนัสแต้มของ relic
//               ตัวคูณ = (ตัวคูณมือ − ศัตรู + โบนัสบวกของ relic) × ผลคูณของ relic
//               รวม = floor(แต้ม × ตัวคูณ) ปัดเศษครั้งเดียวตอนท้าย ภายในเฟสลำดับ relic ไม่มีผล
import { readFileSync } from "node:fs";
export const RULES = JSON.parse(readFileSync(new URL("./rules.json", import.meta.url), "utf8"));
const relicById = Object.fromEntries(RULES.relics.map((r) => [r.id, r]));
const handById = Object.fromEntries(RULES.hands.map((h) => [h.id, h]));

export function counts(s) { const c = [0, 0, 0, 0, 0, 0, 0]; for (const v of s) c[v]++; return c; }

export function detectHand(s) {
  const c = counts(s);
  let pairs = 0, three = false, four = false, five = false;
  for (let v = 1; v <= 6; v++) {
    if (c[v] === 5) five = true; else if (c[v] === 4) four = true; else if (c[v] === 3) three = true; else if (c[v] === 2) pairs++;
  }
  const straight = c[2] === 1 && c[3] === 1 && c[4] === 1 && c[5] === 1 && (c[1] === 1 || c[6] === 1);
  if (five) return "five";
  if (four) return "four";
  if (three && pairs === 1) return "full_house";
  if (straight) return "straight";
  if (three) return "three";
  if (pairs === 2) return "two_pair";
  if (pairs === 1) return "pair";
  return "none";
}

function condOk(c, s, handId, lastHand, sum) {
  switch (c.type) {
    case "always": return true;
    case "has_face": return s.includes(c.n);
    case "hand_in": return c.hands.includes(handId);
    case "max_same_ge": return Math.max(...counts(s)) >= c.k;
    case "all_even": return s.every((v) => v % 2 === 0);
    case "last_hand": return lastHand;
    case "sum_ge": return sum >= c.k;
    default: throw new Error("cond? " + c.type);
  }
}

// s = ไม้ 5 ก้าน, enemy = รายการ effects ของศัตรู, relicIds = รหัส relic ที่ถืออยู่
export function scoreHand(s, enemy, relicIds, lastHand) {
  const handId = detectHand(s);
  const h = handById[handId];
  const zero = new Set(enemy.filter((e) => e.type === "zero_face").map((e) => e.face));
  const sum = s.reduce((a, v) => a + (zero.has(v) ? 0 : v), 0);
  let base = h.base, addPoint = 0, addMult = 0, timesMult = 1;
  let mult = h.mult;
  for (const e of enemy) if (e.type === "mult_minus") mult = Math.max(1, mult - e.n);
  for (const id of relicIds) {
    const r = relicById[id];
    if (!condOk(r.cond, s, handId, lastHand, sum)) continue;
    for (const e of r.effects) {
      if (e.type === "add_point") addPoint += e.v;
      else if (e.type === "add_mult") addMult += e.v;
      else if (e.type === "times_mult") timesMult *= e.f;
      else if (e.type === "add_base") base += e.v;
      else if (e.type === "per_face") {
        for (const v of s) if (e.match === "even" ? v % 2 === 0 : v === e.match) { addPoint += e.add_point ?? 0; addMult += e.add_mult ?? 0; }
      }
    }
  }
  const point = sum + base + addPoint;
  const m = (mult + addMult) * timesMult;
  return { hand: handId, point, mult: m, total: Math.floor(point * m) };
}

// โครงด่าน: 1 ขุม = 10 ด่าน (k = 0..8 ศัตรูธรรมดา, k = 9 บอส) ศัตรูธรรมดาเลือกตายตัวจากเลขขุมกับเลขด่าน (ไม่ใช้ตัวสุ่ม)
// ชนิด/สีของศัตรูเปลี่ยนตามขุม (palette swap ที่ฝั่งภาพ) กติกาไม่เปลี่ยนตามขุม
export const STAGES_PER_HELL = RULES.stages.perHell;
export function stageInfo(h, k) {
  const hell = RULES.hells[h];
  if (k === STAGES_PER_HELL - 1) return { boss: true, enemy: hell.boss, target: hell.bossTarget };
  return { boss: false, enemy: RULES.enemies[(h + k) % RULES.enemies.length], target: hell.target + hell.step * k };
}

// จำนวนมือ/เขย่าใหม่/ค้างสูงสุด ของด่านนั้น
export function stageParams(h, k, relicIds) {
  const info = stageInfo(h, k);
  const base = info.boss ? RULES.stages.boss : RULES.stages.normal;
  let hands = base.hands, shakes = base.shakes, maxHold = 5;
  for (const id of relicIds) for (const e of relicById[id].effects) {
    if (e.type === "extra_hand") hands += e.v;
    if (e.type === "extra_shake") shakes += e.v;
  }
  for (const e of info.enemy.effects) {
    if (e.type === "hands_minus") hands -= e.n;
    if (e.type === "shakes_minus") shakes -= e.n;
    if (e.type === "max_hold") maxHold = Math.min(maxHold, e.n);
  }
  return { hands: Math.max(1, hands), shakes: Math.max(0, shakes), maxHold };
}

// ผ่านด่านที่ 5 และด่านบอสของขุมใดๆ (ยกเว้นบอสขุมสุดท้ายที่จบเกม) จะสุ่ม relic ธรรมดา
export function dropRollAfter(h, k) {
  return (k === 4 || k === STAGES_PER_HELL - 1) && !(h === RULES.hells.length - 1 && k === STAGES_PER_HELL - 1);
}

// ใช้ตัวสุ่มของรอบ (ลำดับการเรียก next() ต้องตรง GML) เรียก 1 ครั้งตัดสินว่าได้ไหม ถ้าได้เรียกอีก 1 ครั้งเลือกชิ้น คืน id หรือ null
// hellNo = เลขขุม 1..8
export function rollPlainDrop(rng, hellNo) {
  const chance = RULES.plainDrop[hellNo - 1];
  if (rng.next() % 100 >= chance) return null;
  const plain = RULES.relics.filter((r) => r.kind === "plain");
  return plain[rng.next() % plain.length].id;
}
