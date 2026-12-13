import { defineChain } from "viem";
// KUB Chain: Mainnet ไม่มี EIP-1559 ธุรกรรมที่ส่งจาก wallet ต้องเป็นแบบ legacy (type: "legacy")
export const kubMainnet = defineChain({
  id: 96, name: "KUB Mainnet",
  nativeCurrency: { name: "KUB", symbol: "KUB", decimals: 18 },
  rpcUrls: { default: { http: ["https://rpc.bitkubchain.io"] } },
  blockExplorers: { default: { name: "KUB Scan", url: "https://www.kubscan.com" } },
});
export const kubTestnet = defineChain({
  id: 25925, name: "KUB Testnet",
  nativeCurrency: { name: "tKUB", symbol: "tKUB", decimals: 18 },
  rpcUrls: { default: { http: ["https://rpc-testnet.bitkubchain.io"] } },
  blockExplorers: { default: { name: "KUB Scan Testnet", url: "https://testnet.kubscan.com" } },
  testnet: true,
});
export const activeChain = import.meta.env.VITE_CHAIN === "mainnet" ? kubMainnet : kubTestnet;
