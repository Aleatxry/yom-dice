// ตรวจว่าลายเซ็นจากโค้ด backend จริง (src/server/claim.mjs, viem) ใช้กับ contract ได้
const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("backend signer (viem) ↔ Charms", function () {
  it("claimFor accepts a signature produced by src/server/claim.mjs", async function () {
    const { signClaim, subRunId } = await import("../../src/server/claim.mjs");
    const [owner, relayer, player] = await ethers.getSigners();
    const key = ethers.Wallet.createRandom();
    const Charms = await ethers.getContractFactory("Charms");
    const charms = await Charms.deploy(owner.address, key.address, "https://x.invalid/");
    const net = await ethers.provider.getNetwork();
    const runId = subRunId("0x" + "ab".repeat(32), 8);
    const signature = await signClaim({
      signerKey: key.privateKey, chainId: Number(net.chainId), contract: await charms.getAddress(),
      player: player.address, runId, tokenId: 4, score: 2980,
    });
    await expect(charms.connect(relayer).claimFor(player.address, runId, 4, 2980, signature))
      .to.emit(charms, "Claimed").withArgs(player.address, 4, 2980, runId);
    expect(await charms.balanceOf(player.address, 4)).to.equal(1);
    // ใช้ runId เดิมซ้ำไม่ได้
    await expect(charms.connect(relayer).claimFor(player.address, runId, 4, 2980, signature)).to.be.reverted;
  });
});
