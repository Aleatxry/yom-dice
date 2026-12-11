// Hardhat 2 + ethers (ตาม Builder Hub kit privy-kub.md ทดสอบ 2026-12-09)
// private key ไม่อยู่ใน repo: ตั้งด้วย `npx hardhat vars set DEPLOYER_PRIVATE_KEY`
// (เก็บไว้นอกโฟลเดอร์นี้ ใน config ของ Hardhat บนเครื่อง)
require("@nomicfoundation/hardhat-toolbox");
const { vars } = require("hardhat/config");

const deployerKey = vars.get("DEPLOYER_PRIVATE_KEY", "");
const accounts = deployerKey ? [deployerKey] : [];

/** @type import('hardhat/config').HardhatUserConfig */
module.exports = {
  solidity: {
    version: "0.8.24",
    settings: {
      optimizer: { enabled: true, runs: 200 },
      // KUB Mainnet ไม่รับ PUSH0 / MCOPY / TLOAD / TSTORE / BASEFEE ห้ามเปลี่ยนเป็นเวอร์ชันใหม่กว่านี้
      evmVersion: "istanbul",
    },
  },
  paths: {
    sources: "./src",
  },
  networks: {
    hardhat: {
      hardfork: "istanbul",
      chains: { 96: { hardforkHistory: { merge: 0 } } },
    },
    kubTestnet: {
      url: "https://rpc-testnet.bitkubchain.io",
      chainId: 25925,
      accounts,
    },
    kubMainnet: {
      url: "https://rpc.bitkubchain.io",
      chainId: 96,
      accounts,
    },
  },
  etherscan: {
    apiKey: { kubMainnet: "no-api-key", kubTestnet: "no-api-key" },
    customChains: [
      {
        network: "kubMainnet",
        chainId: 96,
        urls: { apiURL: "https://www.kubscan.com/api", browserURL: "https://www.kubscan.com" },
      },
      {
        network: "kubTestnet",
        chainId: 25925,
        urls: { apiURL: "https://testnet.kubscan.com/api", browserURL: "https://testnet.kubscan.com" },
      },
    ],
  },
  sourcify: { enabled: false },
};
