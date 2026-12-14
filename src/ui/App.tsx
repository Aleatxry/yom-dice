import { useEffect, useRef, useState } from "react";
import { store, type Difficulty } from "./store";
import { makeInit, makeWallet, parseGameMessage } from "../bridge/protocol.mjs";
import { createRunGuard } from "../bridge/guard.mjs";
import { useWallet, shortAddr } from "./wallet";
import { activeChain } from "./chain";

type Screen = "menu" | "play" | "settings" | "stats" | "skin";
const LABEL: Record<string, string> = { easy: "Easy", normal: "Normal", hard: "Hard" };

function Top({ back }: { back?: () => void }) {
  const w = useWallet();
  return (
    <div className="top">
      {back ? <button className="chip" onClick={back} style={{ cursor: "pointer" }}>&lt; Back</button>
        : !w.enabled ? <span className="chip" title="VITE_PRIVY_APP_ID is not set">Login unavailable</span>
        : !w.ready ? <span className="chip">Loading...</span>
        : w.address ? <button className="chip" style={{ cursor: "pointer" }} onClick={w.logout} aria-label="Log out">{shortAddr(w.address)} · Log out</button>
        : <button className="chip" style={{ cursor: "pointer" }} onClick={w.login}>Log in</button>}
      <span className="chip">{activeChain.name}</span>
    </div>
  );
}

function Menu({ go }: { go: (s: Screen, d?: Difficulty) => void }) {
  const [diff, setDiff] = useState<Difficulty>(store.difficulty());
  const pick = (d: Difficulty) => { setDiff(d); store.setDifficulty(d); };
  return (
    <>
      <Top />
      <div className="title"><div className="t1">Loss<br />and Woe</div><div className="t2">THE EIGHT HELLS</div></div>
      <div className="menu">
        <div className="seg" role="group" aria-label="Difficulty">
          {(["easy", "normal", "hard"] as const).map((d) => (
            <button key={d} aria-pressed={diff === d} onClick={() => pick(d)}>{LABEL[d]}</button>
          ))}
        </div>
        <button className="btn" onClick={() => go("play", diff)}>Start <small>Story: 8 hells</small></button>
        <button className="btn" disabled={!store.hasSave()} onClick={() => go("play", diff)}>Continue <small>{store.hasSave() ? "Save found" : "No save"}</small></button>
        <button className="btn" onClick={() => go("play", "infinite")}>Endless <small>Samsara</small></button>
        <div className="row3">
          <button className="btn" onClick={() => go("skin")}>Skins</button>
          <button className="btn" onClick={() => go("settings")}>Settings</button>
          <button className="btn" onClick={() => go("stats")}>Stats</button>
        </div>
      </div>
    </>
  );
}

function Settings({ back }: { back: () => void }) {
  const [sound, setSound] = useState(store.sound());
  return (
    <>
      <Top back={back} /><h2>Settings</h2>
      <div className="card">
        <button className="btn" aria-pressed={sound} onClick={() => { setSound(!sound); store.setSound(!sound); }}>
          Sound: {sound ? "On" : "Off"}
        </button>
      </div>
    </>
  );
}

function Stats({ back }: { back: () => void }) {
  const s = store.stats();
  return (
    <>
      <Top back={back} /><h2>Stats</h2>
      <div className="card">
        <div className="stat"><span>Runs played</span><b>{s.runs}</b></div>
        <div className="stat"><span>Wins</span><b>{s.wins}</b></div>
        <div className="stat"><span>Best score</span><b>{s.best}</b></div>
      </div>
      <p className="note">Stats are stored on this device only and are lost if browser data is cleared. On-chain stats (NFTs earned) will be added once the wallet is connected.</p>
    </>
  );
}

function Skin({ back }: { back: () => void }) {
  return (
    <>
      <Top back={back} /><h2>Stick Skins</h2>
      <p className="note">Coming soon. The USDT skin shop opens once the official USDT address is announced on event day.</p>
    </>
  );
}

function Play({ diff, back }: { diff: Difficulty; back: () => void }) {
  const w = useWallet();
  const frame = useRef<HTMLIFrameElement>(null);
  const guard = useRef(createRunGuard());
  const [log, setLog] = useState<string[]>([]);
  const add = (t: string) => setLog((l) => [...l.slice(-30), t]);
  useEffect(() => {
    const onMsg = (e: MessageEvent) => {
      if (e.origin !== location.origin || e.source !== frame.current?.contentWindow) return;
      const r = parseGameMessage(e.data);
      if (!r.ok) return add("Dropped message: " + r.error);
      const m = r.msg;
      const post = (o: object) => frame.current?.contentWindow?.postMessage(o, location.origin);
      if (m.type === "ready") { post(makeWallet(w.address)); return add("Web -> game: wallet " + (w.address ?? "(not logged in)")); }
      if (m.type === "login") { w.login(); return add("Game asked for login"); }
      if (m.type === "start") {
        if (w.enabled && !w.address) return add("Login required first (game will wait)");
        // MOCK for bridge testing only: the real api/start is not connected yet
        const runId = "0x" + Array.from(crypto.getRandomValues(new Uint8Array(32)), (b) => b.toString(16).padStart(2, "0")).join("");
        guard.current.issue(runId);
        const seed = crypto.getRandomValues(new Uint32Array(1))[0] || 1;
        post(makeInit({ runId, seed, difficulty: m.difficulty, owned: [] }));
        return add("Web -> game: init (mock) " + m.difficulty);
      }
      if (m.type === "stage" && !guard.current.acceptStage(m.runId)) return add("Dropped unknown stage");
      if (m.type === "end") {
        if (!guard.current.acceptEnd(m.runId)) return add("Dropped duplicate/unknown end");
        store.recordRun(m.result === "win", m.score);
      }
      add("Game -> web: " + JSON.stringify(m));
    };
    addEventListener("message", onMsg);
    return () => removeEventListener("message", onMsg);
  }, [diff, w.address, w.enabled, w.login]);
  useEffect(() => { frame.current?.contentWindow?.postMessage(makeWallet(w.address), location.origin); }, [w.address]);
  return (
    <>
      <Top back={back} /><h2>Play · {diff === "infinite" ? "Endless" : LABEL[diff]}</h2>
      <p className="note">This is a mock game for testing the bridge. The real GameMaker game will replace it. The run id and seed are mock values, not issued by api/start.</p>
      <iframe ref={frame} src="/dev/mock-game.html" title="Game" />
      <pre aria-live="polite">{log.join("\n")}</pre>
    </>
  );
}

export function App() {
  const [screen, setScreen] = useState<Screen>("menu");
  const [diff, setDiff] = useState<Difficulty>("normal");
  const home = () => setScreen("menu");
  return (
    <main className="app">
      {screen === "menu" && <Menu go={(s, d) => { if (d) setDiff(d); setScreen(s); }} />}
      {screen === "play" && <Play diff={diff} back={home} />}
      {screen === "settings" && <Settings back={home} />}
      {screen === "stats" && <Stats back={home} />}
      {screen === "skin" && <Skin back={home} />}
    </main>
  );
}
