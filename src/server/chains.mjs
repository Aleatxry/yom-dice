import { defineChain } from "viem";
export const kubMainnet = defineChain({ id: 96, name: "KUB Mainnet", nativeCurrency: { name: "KUB", symbol: "KUB", decimals: 18 },
  rpcUrls: { default: { http: ["https://rpc.bitkubchain.io"] } } });
export const kubTestnet = defineChain({ id: 25925, name: "KUB Testnet", nativeCurrency: { name: "tKUB", symbol: "tKUB", decimals: 18 },
  rpcUrls: { default: { http: ["https://rpc-testnet.bitkubchain.io"] } }, testnet: true });
