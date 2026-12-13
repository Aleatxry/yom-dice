// ตรรกะ api/claim: ตัดสินรางวัล NFT ต่อขุม + เซ็นรับรอง EIP-712
// ค่าตัวเลขโอกาส (NFT_CHANCE, RARITY_BY_DIFFICULTY) เป็น ***ร่าง*** ยังไม่ได้ทดสอบเล่นจริง
import { createHmac } from "node:crypto";
import { keccak256, encodePacked } from "viem";
import { privateKeyToAccount } from "viem/accounts";
import { readFileSync } from "node:fs";

const charms = JSON.parse(readFileSync(new URL("../game-logic/charms.json", import.meta.url), "utf8")).charms;

// โอกาสได้ NFT ตอนผ่านขุม 1..7 (%) ขุม 8 ที่ชนะ = การันตี 100%
export const NFT_CHANCE = [3, 5, 8, 12, 18, 25, 35];
export const RARITY_BY_DIFFICULTY = {
  easy:     { common: 70, rare: 25, legendary: 5 },
  normal:   { common: 60, rare: 32, legendary: 8 },
  hard:     { common: 45, rare: 40, legendary: 15 },
  infinite: { common: 60, rare: 32, legendary: 8 },
};
// เพดานคะแนนต่อรอบ: ค่าชั่วคราว กันตัวเลขบ้า ๆ จนกว่าจะมีตัวเล่นซ้ำจริง
export const MAX_RUN_SCORE = 60000;

// ตัวสุ่มที่ "เล่นซ้ำได้": ผลขึ้นกับ secret + runId + ป้ายชื่อ เท่านั้น
// ผู้เล่นเรียก claim ซ้ำกี่ครั้งก็ได้ผลเดิม จึงไล่สุ่มหาของหายากไม่ได้
function uniform(secret, runId, label) {
  const h = createHmac("sha256", secret).update(`drop|${runId}|${label}`).digest();
  return h.readUInt32BE(0) / 2 ** 32;
}

export function subRunId(runId, stage) {
  return keccak256(encodePacked(["bytes32", "uint8"], [runId, stage]));
}

export function clearedStages(result, stage) {
  return result === "win" ? 8 : Math.max(0, stage - 1);
}

export function rollDrops({ secret, runId, result, stage, difficulty }) {
  const odds = RARITY_BY_DIFFICULTY[difficulty];
  if (!odds) throw new Error("bad-difficulty");
  const out = [];
  for (let s = 1; s <= clearedStages(result, stage); s++) {
    const guaranteed = s === 8;
    if (!guaranteed && uniform(secret, runId, `has${s}`) * 100 >= NFT_CHANCE[s - 1]) continue;
    const r = uniform(secret, runId, `rar${s}`) * 100;
    const rarity = r < odds.common ? "common" : r < odds.common + odds.rare ? "rare" : "legendary";
    const pool = charms.filter((c) => c.rarity === rarity);
    const pick = pool[Math.floor(uniform(secret, runId, `pick${s}`) * pool.length)];
    out.push({ stage: s, tokenId: pick.id, rarity });
  }
  return out;
}

const TYPES = { Claim: [
  { name: "player", type: "address" }, { name: "runId", type: "bytes32" },
  { name: "tokenId", type: "uint256" }, { name: "score", type: "uint256" } ] };

export async function signClaim({ signerKey, chainId, contract, player, runId, tokenId, score }) {
  const account = privateKeyToAccount(signerKey);
  return account.signTypedData({
    domain: { name: "Charms", version: "1", chainId, verifyingContract: contract },
    types: TYPES, primaryType: "Claim",
    message: { player, runId, tokenId: BigInt(tokenId), score: BigInt(score) },
  });
}
