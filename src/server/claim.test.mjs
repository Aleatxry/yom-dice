import test from "node:test";
import assert from "node:assert/strict";
import { recoverTypedDataAddress } from "viem";
import { privateKeyToAccount } from "viem/accounts";
import { rollDrops, signClaim, subRunId, clearedStages } from "./claim.mjs";

const secret = "test-secret-not-real-0123456789";
const runId = "0x" + "ab".repeat(32);
const signerKey = "0x" + "11".repeat(32); // คีย์ทดสอบเท่านั้น ไม่ใช่คีย์จริง

test("drops are deterministic for the same run", () => {
  const a = rollDrops({ secret, runId, result: "win", stage: 8, difficulty: "normal" });
  const b = rollDrops({ secret, runId, result: "win", stage: 8, difficulty: "normal" });
  assert.deepEqual(a, b);
});
test("winning run always drops an NFT at stage 8", () => {
  for (let i = 0; i < 50; i++) {
    const id = "0x" + i.toString(16).padStart(64, "0");
    const d = rollDrops({ secret, runId: id, result: "win", stage: 8, difficulty: "easy" });
    assert.ok(d.some((x) => x.stage === 8));
  }
});
test("losing at stage 1 clears nothing; stage 3 loss clears 2", () => {
  assert.equal(clearedStages("lose", 1), 0);
  assert.equal(clearedStages("lose", 3), 2);
  assert.deepEqual(rollDrops({ secret, runId, result: "lose", stage: 1, difficulty: "hard" }), []);
});
test("drop rate is plausible and harder difficulty gives more legendary", () => {
  const count = (diff) => { let leg = 0, tot = 0;
    for (let i = 0; i < 4000; i++) {
      const id = "0x" + i.toString(16).padStart(64, "0");
      for (const d of rollDrops({ secret, runId: id, result: "win", stage: 8, difficulty: diff })) { tot++; if (d.rarity === "legendary") leg++; }
    } return { leg, tot }; };
  const e = count("easy"), h = count("hard");
  assert.ok(e.tot / 4000 > 1.8 && e.tot / 4000 < 2.3, `avg NFT per win run ${e.tot / 4000}`);
  assert.ok(h.leg / h.tot > e.leg / e.tot);
});
test("signature recovers to the signer address", async () => {
  const contract = "0x" + "cd".repeat(20), player = "0x" + "11".repeat(20);
  const rid = subRunId(runId, 8);
  const signature = await signClaim({ signerKey, chainId: 96, contract, player, runId: rid, tokenId: 4, score: 2980 });
  const who = await recoverTypedDataAddress({
    domain: { name: "Charms", version: "1", chainId: 96, verifyingContract: contract },
    types: { Claim: [{ name: "player", type: "address" }, { name: "runId", type: "bytes32" }, { name: "tokenId", type: "uint256" }, { name: "score", type: "uint256" }] },
    primaryType: "Claim", message: { player, runId: rid, tokenId: 4n, score: 2980n }, signature });
  assert.equal(who, privateKeyToAccount(signerKey).address);
});
