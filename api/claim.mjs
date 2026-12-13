// POST /api/claim  { player, runId, seed, difficulty, issuedAt, result, stage, score, actions }
// → { verified, drops: [{ stage, tokenId, rarity, runId, score, signature }] }
import { verifyRun } from "../src/server/run-token.mjs";
import { makeRelayer } from "../src/server/relay.mjs";
import { kubMainnet, kubTestnet } from "../src/server/chains.mjs";
import { rollDrops, signClaim, subRunId, MAX_RUN_SCORE } from "../src/server/claim.mjs";

const isInt = Number.isInteger;

export default async function handler(req, res) {
  if (req.method !== "POST") return res.status(405).json({ error: "method" });
  const { RUN_SECRET: secret, SIGNER_PRIVATE_KEY: signerKey, CHARMS_ADDRESS: contract, CHAIN_ID } = process.env;
  const chainId = Number(CHAIN_ID);
  if (!secret || !signerKey || !contract || !chainId) return res.status(500).json({ error: "server-not-configured" });

  const b = req.body ?? {};
  const bad = (error) => res.status(400).json({ error });
  if (!verifyRun({ secret, player: b.player, runId: b.runId, seed: b.seed, difficulty: b.difficulty, issuedAt: b.issuedAt }))
    return bad("bad-run");
  if (!["win", "lose"].includes(b.result)) return bad("bad-result");
  if (!isInt(b.stage) || b.stage < 1 || b.stage > 8) return bad("bad-stage");
  if (!isInt(b.score) || b.score < 0 || b.score > MAX_RUN_SCORE) return bad("bad-score");
  if (!Array.isArray(b.actions) || b.actions.length > 5000 || !b.actions.every(isInt)) return bad("bad-actions");
  if (b.result === "win" && b.stage !== 8) return bad("win-needs-stage-8");

  // TODO(ตัวเล่นซ้ำ): เมื่อกติกานิ่ง ต้องเล่น seed + actions ซ้ำฝั่ง JS แล้วเทียบ score ตรงนี้
  // ตอนนี้ยังไม่ได้ตรวจ จึงตอบ verified:false และผู้เล่นปลอมคะแนนได้ (เพดานแค่กันตัวเลขบ้า ๆ)
  const drops = rollDrops({ secret, runId: b.runId, result: b.result, stage: b.stage, difficulty: b.difficulty });
  const signed = [];
  for (const d of drops) {
    const runId = subRunId(b.runId, d.stage);
    const signature = await signClaim({ signerKey, chainId, contract, player: b.player, runId, tokenId: d.tokenId, score: b.score });
    signed.push({ ...d, runId, score: b.score, signature });
  }
  // ถ้าตั้ง RELAYER_PRIVATE_KEY backend จะส่ง claimFor จ่าย gas แทนผู้เล่น (ต้องมี KUB ใน wallet นั้น)
  // ระวัง: รอใบเสร็จทีละชิ้น ถ้ามีหลายชิ้นอาจเกินเวลาของ Vercel function ให้ตั้ง maxDuration เพิ่ม
  let txs;
  if (process.env.RELAYER_PRIVATE_KEY && signed.length) {
    const chain = chainId === 96 ? kubMainnet : kubTestnet;
    txs = await makeRelayer({ relayerKey: process.env.RELAYER_PRIVATE_KEY, chain, contract })(signed, b.player);
  }
  return res.status(200).json({ verified: false, drops: signed, txs });
}
