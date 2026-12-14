// ประเมินแก๊สของ deploy และ mint บน Hardhat network จำลอง (ไม่ใช้เหรียญจริง)
// ตัวเลขบน KUB จริงอาจต่างเล็กน้อย ใช้เป็นแนวทางว่าต้องมี KUB เท่าไร
const { ethers } = require("hardhat");

async function sign(signer, charms, player, runId, tokenId, score) {
  const net = await ethers.provider.getNetwork();
  return signer.signTypedData(
    { name: "Charms", version: "1", chainId: net.chainId, verifyingContract: await charms.getAddress() },
    { Claim: [{ name: "player", type: "address" }, { name: "runId", type: "bytes32" }, { name: "tokenId", type: "uint256" }, { name: "score", type: "uint256" }] },
    { player, runId, tokenId, score });
}

(async () => {
  const [owner, relayer, p1, p2] = await ethers.getSigners();
  const signer = ethers.Wallet.createRandom();
  const F = await ethers.getContractFactory("Charms");
  const charms = await F.deploy(owner.address, signer.address, "https://example.invalid/");
  const dep = await charms.deploymentTransaction().wait();
  const out = { deploy: dep.gasUsed };

  const mint = async (player, n, tokenId) => {
    const runId = ethers.zeroPadValue(ethers.toBeHex(n), 32);
    const sig = await sign(signer, charms, player.address, runId, tokenId, 2980);
    const r = await (await charms.connect(relayer).claimFor(player.address, runId, tokenId, 2980, sig)).wait();
    return r.gasUsed;
  };
  out.mintFirstEver = await mint(p1, 1, 4);      // ผู้เล่นใหม่ + token ใหม่ (แพงสุด)
  out.mintSameTokenAgain = await mint(p1, 2, 4); // token เดิม ผู้เล่นเดิม (ถูกสุด)
  out.mintNewPlayerOldToken = await mint(p2, 3, 4);
  for (const [k, v] of Object.entries(out)) console.log(k.padEnd(22), v.toString());
})();
