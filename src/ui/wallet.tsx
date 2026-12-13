import { createContext, useContext, type ReactNode } from "react";
import { PrivyProvider, usePrivy } from "@privy-io/react-auth";
import { activeChain, kubMainnet, kubTestnet } from "./chain";

export type WalletState = {
  enabled: boolean;          // false = ยังไม่ได้ตั้ง VITE_PRIVY_APP_ID
  ready: boolean;
  address: string | null;
  login: () => void;
  logout: () => void;
};
const off: WalletState = { enabled: false, ready: true, address: null, login: () => {}, logout: () => {} };
const Ctx = createContext<WalletState>(off);
export const useWallet = () => useContext(Ctx);

function Bridge({ children }: { children: ReactNode }) {
  const { ready, authenticated, user, login, logout } = usePrivy();
  const address = authenticated ? (user?.wallet?.address ?? null) : null;
  return <Ctx.Provider value={{ enabled: true, ready, address, login, logout }}>{children}</Ctx.Provider>;
}

export function WalletProvider({ children }: { children: ReactNode }) {
  const appId = import.meta.env.VITE_PRIVY_APP_ID as string | undefined;
  if (!appId) return <Ctx.Provider value={off}>{children}</Ctx.Provider>;
  return (
    <PrivyProvider appId={appId} config={{
      // KUB Wallet ล็อกอินผ่าน Privy ไม่ได้ จึงเปิดเฉพาะอีเมล/Google และ wallet ที่ต่อได้มาตรฐาน
      loginMethods: ["google", "email", "wallet"],
      supportedChains: [kubMainnet, kubTestnet],
      defaultChain: activeChain,
      embeddedWallets: { ethereum: { createOnLogin: "users-without-wallets" } },
    }}>
      <Bridge>{children}</Bridge>
    </PrivyProvider>
  );
}

export const shortAddr = (a: string) => a.slice(0, 6) + "…" + a.slice(-4);
