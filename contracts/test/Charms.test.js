const { expect } = require("chai");
const { ethers } = require("hardhat");
const { loadFixture, time } = require("@nomicfoundation/hardhat-toolbox/network-helpers");

const BASE = "https://example.test/metadata/";
const runId = (n) => ethers.id(`run-${n}`);

async function signClaim(signerWallet, contract, { player, runId, tokenId, score }, domainOverride = {}) {
  const { chainId } = await ethers.provider.getNetwork();
  const domain = {
    name: "Charms",
    version: "1",
    chainId,
    verifyingContract: await contract.getAddress(),
    ...domainOverride,
  };
  const types = {
    Claim: [
      { name: "player", type: "address" },
      { name: "runId", type: "bytes32" },
      { name: "tokenId", type: "uint256" },
      { name: "score", type: "uint256" },
    ],
  };
  return signerWallet.signTypedData(domain, types, { player, runId, tokenId, score });
}

async function deploy() {
  const [owner, backend, player, other] = await ethers.getSigners();
  const Charms = await ethers.getContractFactory("Charms");
  const charms = await Charms.deploy(owner.address, backend.address, BASE);
  return { charms, owner, backend, player, other };
}

describe("Charms", function () {
  describe("claim", function () {
    it("mints 1 charm with a valid signer signature and emits Claimed", async function () {
      const { charms, backend, player } = await loadFixture(deploy);
      const c = { player: player.address, runId: runId(1), tokenId: 6, score: 2450 };
      const sig = await signClaim(backend, charms, c);

      await expect(charms.connect(player).claim(c.runId, c.tokenId, c.score, sig))
        .to.emit(charms, "Claimed")
        .withArgs(player.address, 6, 2450, c.runId);
      expect(await charms.balanceOf(player.address, 6)).to.equal(1);
      expect(await charms.claimed(c.runId)).to.equal(true);
    });

    it("rejects claiming the same runId twice", async function () {
      const { charms, backend, player } = await loadFixture(deploy);
      const c = { player: player.address, runId: runId(1), tokenId: 1, score: 100 };
      const sig = await signClaim(backend, charms, c);
      await charms.connect(player).claim(c.runId, c.tokenId, c.score, sig);

      await expect(charms.connect(player).claim(c.runId, c.tokenId, c.score, sig))
        .to.be.revertedWithCustomError(charms, "AlreadyClaimed")
        .withArgs(c.runId);
    });

    it("rejects a signature from someone who is not the signer", async function () {
      const { charms, player, other } = await loadFixture(deploy);
      const c = { player: player.address, runId: runId(1), tokenId: 9, score: 9999 };
      const forged = await signClaim(other, charms, c);

      await expect(
        charms.connect(player).claim(c.runId, c.tokenId, c.score, forged)
      ).to.be.revertedWithCustomError(charms, "InvalidSignature");
    });

    it("rejects garbage signature bytes", async function () {
      const { charms, player } = await loadFixture(deploy);
      await expect(
        charms.connect(player).claim(runId(1), 1, 1, "0x1234")
      ).to.be.revertedWithCustomError(charms, "InvalidSignature");
    });

    it("rejects token IDs outside 1–10 even with a valid signature", async function () {
      const { charms, backend, player } = await loadFixture(deploy);
      for (const tokenId of [0, 11]) {
        const c = { player: player.address, runId: runId(tokenId), tokenId, score: 1 };
        const sig = await signClaim(backend, charms, c);
        await expect(charms.connect(player).claim(c.runId, c.tokenId, c.score, sig))
          .to.be.revertedWithCustomError(charms, "InvalidTokenId")
          .withArgs(tokenId);
      }
    });

    it("rejects a changed score (score is covered by the signature)", async function () {
      const { charms, backend, player } = await loadFixture(deploy);
      const c = { player: player.address, runId: runId(1), tokenId: 2, score: 2000 };
      const sig = await signClaim(backend, charms, c);

      await expect(
        charms.connect(player).claim(c.runId, c.tokenId, 999999, sig)
      ).to.be.revertedWithCustomError(charms, "InvalidSignature");
    });

    it("rejects a changed tokenId (player cannot upgrade rarity)", async function () {
      const { charms, backend, player } = await loadFixture(deploy);
      const c = { player: player.address, runId: runId(1), tokenId: 1, score: 2000 };
      const sig = await signClaim(backend, charms, c);

      await expect(
        charms.connect(player).claim(c.runId, 10, c.score, sig)
      ).to.be.revertedWithCustomError(charms, "InvalidSignature");
    });

    it("rejects a signature made for another wallet (no front-running)", async function () {
      const { charms, backend, player, other } = await loadFixture(deploy);
      const c = { player: player.address, runId: runId(1), tokenId: 3, score: 2000 };
      const sig = await signClaim(backend, charms, c);

      await expect(
        charms.connect(other).claim(c.runId, c.tokenId, c.score, sig)
      ).to.be.revertedWithCustomError(charms, "InvalidSignature");
    });

    it("rejects a signature made for another chain (testnet sig cannot replay on mainnet)", async function () {
      const { charms, backend, player } = await loadFixture(deploy);
      const c = { player: player.address, runId: runId(1), tokenId: 4, score: 2000 };
      const sig = await signClaim(backend, charms, c, { chainId: 25925 });

      await expect(
        charms.connect(player).claim(c.runId, c.tokenId, c.score, sig)
      ).to.be.revertedWithCustomError(charms, "InvalidSignature");
    });

    it("rejects a signature made for another contract address", async function () {
      const { charms, backend, player, other } = await loadFixture(deploy);
      const c = { player: player.address, runId: runId(1), tokenId: 4, score: 2000 };
      const sig = await signClaim(backend, charms, c, { verifyingContract: other.address });

      await expect(
        charms.connect(player).claim(c.runId, c.tokenId, c.score, sig)
      ).to.be.revertedWithCustomError(charms, "InvalidSignature");
    });
  });

  describe("claimFor (backend pays gas)", function () {
    it("a relayer can submit the claim and the charm goes to the signed player", async function () {
      const { charms, backend, player, other: relayer } = await loadFixture(deploy);
      const c = { player: player.address, runId: runId(1), tokenId: 7, score: 1500 };
      const sig = await signClaim(backend, charms, c);

      await expect(charms.connect(relayer).claimFor(c.player, c.runId, c.tokenId, c.score, sig))
        .to.emit(charms, "Claimed")
        .withArgs(player.address, 7, 1500, c.runId);
      expect(await charms.balanceOf(player.address, 7)).to.equal(1);
      expect(await charms.balanceOf(relayer.address, 7)).to.equal(0);
    });

    it("a relayer cannot redirect the charm to another wallet", async function () {
      const { charms, backend, player, other: relayer } = await loadFixture(deploy);
      const c = { player: player.address, runId: runId(1), tokenId: 7, score: 1500 };
      const sig = await signClaim(backend, charms, c);

      await expect(
        charms.connect(relayer).claimFor(relayer.address, c.runId, c.tokenId, c.score, sig)
      ).to.be.revertedWithCustomError(charms, "InvalidSignature");
    });

    it("claim and claimFor share the same runId guard", async function () {
      const { charms, backend, player, other: relayer } = await loadFixture(deploy);
      const c = { player: player.address, runId: runId(1), tokenId: 2, score: 10 };
      const sig = await signClaim(backend, charms, c);
      await charms.connect(relayer).claimFor(c.player, c.runId, c.tokenId, c.score, sig);

      await expect(charms.connect(player).claim(c.runId, c.tokenId, c.score, sig))
        .to.be.revertedWithCustomError(charms, "AlreadyClaimed")
        .withArgs(c.runId);
    });

    it("daily limit counts the player, not the relayer", async function () {
      const { charms, owner, backend, player, other: relayer } = await loadFixture(deploy);
      await charms.connect(owner).setDailyLimit(true);
      const [, , , , player2] = await ethers.getSigners();

      const send = async (who, n) => {
        const c = { player: who.address, runId: runId(n), tokenId: 1, score: 1 };
        return charms
          .connect(relayer)
          .claimFor(c.player, c.runId, c.tokenId, c.score, await signClaim(backend, charms, c));
      };
      await send(player, 1);
      await send(player2, 2); // relayer ส่งให้คนอื่นได้ในวันเดียวกัน
      await expect(send(player, 3)).to.be.revertedWithCustomError(charms, "DailyLimitReached").withArgs(player.address);
    });

    it("rejects the zero address as player", async function () {
      const { charms, other: relayer } = await loadFixture(deploy);
      await expect(
        charms.connect(relayer).claimFor(ethers.ZeroAddress, runId(1), 1, 1, "0x")
      ).to.be.revertedWithCustomError(charms, "ZeroAddress");
    });
  });

  describe("setSigner", function () {
    it("only the owner can change the signer", async function () {
      const { charms, player, other } = await loadFixture(deploy);
      await expect(charms.connect(player).setSigner(other.address))
        .to.be.revertedWithCustomError(charms, "OwnableUnauthorizedAccount")
        .withArgs(player.address);
    });

    it("after rotation the old signer's signatures stop working", async function () {
      const { charms, owner, backend, player, other } = await loadFixture(deploy);
      await expect(charms.connect(owner).setSigner(other.address))
        .to.emit(charms, "SignerChanged")
        .withArgs(backend.address, other.address);

      const c = { player: player.address, runId: runId(1), tokenId: 5, score: 1 };
      const oldSig = await signClaim(backend, charms, c);
      await expect(
        charms.connect(player).claim(c.runId, c.tokenId, c.score, oldSig)
      ).to.be.revertedWithCustomError(charms, "InvalidSignature");

      const newSig = await signClaim(other, charms, c);
      await charms.connect(player).claim(c.runId, c.tokenId, c.score, newSig);
      expect(await charms.balanceOf(player.address, 5)).to.equal(1);
    });

    it("rejects the zero address", async function () {
      const { charms, owner } = await loadFixture(deploy);
      await expect(charms.connect(owner).setSigner(ethers.ZeroAddress)).to.be.revertedWithCustomError(
        charms,
        "ZeroAddress"
      );
    });
  });

  describe("daily limit (fallback plan)", function () {
    it("is off by default: one wallet can claim twice in a day", async function () {
      const { charms, backend, player } = await loadFixture(deploy);
      for (const n of [1, 2]) {
        const c = { player: player.address, runId: runId(n), tokenId: 1, score: 1 };
        await charms.connect(player).claim(c.runId, c.tokenId, c.score, await signClaim(backend, charms, c));
      }
      expect(await charms.balanceOf(player.address, 1)).to.equal(2);
    });

    it("when on: second claim the same day reverts, next day works", async function () {
      const { charms, owner, backend, player } = await loadFixture(deploy);
      await charms.connect(owner).setDailyLimit(true);

      const claimN = async (n) => {
        const c = { player: player.address, runId: runId(n), tokenId: 1, score: 1 };
        return charms.connect(player).claim(c.runId, c.tokenId, c.score, await signClaim(backend, charms, c));
      };
      await claimN(1);
      await expect(claimN(2)).to.be.revertedWithCustomError(charms, "DailyLimitReached").withArgs(player.address);

      await time.increase(24 * 60 * 60);
      await claimN(3);
      expect(await charms.balanceOf(player.address, 1)).to.equal(2);
    });

    it("only the owner can toggle it", async function () {
      const { charms, player } = await loadFixture(deploy);
      await expect(charms.connect(player).setDailyLimit(true)).to.be.revertedWithCustomError(
        charms,
        "OwnableUnauthorizedAccount"
      );
    });
  });

  describe("uri", function () {
    it("returns {base}{id}.json in decimal", async function () {
      const { charms } = await loadFixture(deploy);
      expect(await charms.uri(3)).to.equal(`${BASE}3.json`);
      expect(await charms.uri(10)).to.equal(`${BASE}10.json`);
    });

    it("owner can change the base URI, others cannot", async function () {
      const { charms, owner, player } = await loadFixture(deploy);
      await charms.connect(owner).setBaseURI("https://yom.example/metadata/");
      expect(await charms.uri(7)).to.equal("https://yom.example/metadata/7.json");
      await expect(charms.connect(player).setBaseURI("x")).to.be.revertedWithCustomError(
        charms,
        "OwnableUnauthorizedAccount"
      );
    });
  });
});
