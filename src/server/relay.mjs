// ส่งธุรกรรม claimFor โดย backend จ่าย gas แทนผู้เล่น
// KUB Mainnet ไม่มี EIP-1559 จึงส่งแบบ legacy (gasPrice) เสมอ
import { createWalletClient, createPublicClient, http } from "viem";
import { privateKeyToAccount } from "viem/accounts";

export const CHARMS_ABI = [{
  type: "function", name: "claimFor", stateMutability: "nonpayable", outputs: [],
  inputs: [
    { name: "player", type: "address" }, { name: "runId", type: "bytes32" },
    { name: "tokenId", type: "uint256" }, { name: "score", type: "uint256" },
    { name: "sig", type: "bytes" },
  ],
}];

export function makeRelayer({ relayerKey, chain, contract, rpcUrl }) {
  const account = privateKeyToAccount(relayerKey);
  const transport = http(rpcUrl ?? chain.rpcUrls.default.http[0]);
  const wallet = createWalletClient({ account, chain, transport });
  const pub = createPublicClient({ chain, transport });

  // ส่งทีละชิ้นตามลำดับ (nonce ของ wallet เดียวต้องเรียง) คืนรายการ { runId, hash, status }
  return async function relay(drops, player) {
    const results = [];
    for (const d of drops) {
      try {
        const gasPrice = await pub.getGasPrice();
        const hash = await wallet.writeContract({
          address: contract, abi: CHARMS_ABI, functionName: "claimFor",
          args: [player, d.runId, BigInt(d.tokenId), BigInt(d.score), d.signature],
          type: "legacy", gasPrice,
        });
        const rc = await pub.waitForTransactionReceipt({ hash, timeout: 60_000 });
        results.push({ runId: d.runId, tokenId: d.tokenId, hash, status: rc.status });
      } catch (e) {
        // ล้มเหลวชิ้นเดียวไม่ควรทำให้ชิ้นอื่นหาย: ลายเซ็นยังใช้ได้ ผู้เล่นลองใหม่/เรียก claim เองได้
        results.push({ runId: d.runId, tokenId: d.tokenId, hash: null, status: "error", error: String(e.shortMessage ?? e.message).slice(0, 200) });
      }
    }
    return results;
  };
}
