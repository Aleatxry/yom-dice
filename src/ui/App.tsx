import { useEffect, useRef, useState } from "react";
import { store, type Difficulty } from "./store";
import { makeInit, makeWallet, parseGameMessage } from "../bridge/protocol.mjs";
import { createRunGuard } from "../bridge/guard.mjs";
import { useWallet, shortAddr } from "./wallet";
import { activeChain } from "./chain";

type Screen = "menu" | "play" | "settings" | "stats" | "skin";
const LABEL: Record<string, string> = { easy: "ง่าย", normal: "ปกติ", hard: "ยาก" };

function Top({ back }: { back?: () => void }) {
  const w = useWallet();
  return (
    <div className="top">
      {back ? <button className="chip" onClick={back} style={{ cursor: "pointer" }}>← กลับ</button>
        : !w.enabled ? <span className="chip" title="ยังไม่ได้ตั้ง VITE_PRIVY_APP_ID">ล็อกอินยังไม่เปิด</span>
        : !w.ready ? <span className="chip">กำลังโหลด…</span>
        : w.address ? <button className="chip" style={{ cursor: "pointer" }} onClick={w.logout} aria-label="ออกจากระบบ">{shortAddr(w.address)} · ออก</button>
        : <button className="chip" style={{ cursor: "pointer" }} onClick={w.login}>ล็อกอิน</button>}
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
      <div className="title"><div className="t1">ทอยชะตา<br />พญายม</div><div className="t2">YOM'S FORTUNE</div></div>
      <div className="menu">
        <div className="seg" role="group" aria-label="ความยาก">
          {(["easy", "normal", "hard"] as const).map((d) => (
            <button key={d} aria-pressed={diff === d} onClick={() => pick(d)}>{LABEL[d]}</button>
          ))}
        </div>
        <button className="btn" onClick={() => go("play", diff)}>เริ่มเกม <small>เนื้อเรื่อง 8 ขุม</small></button>
        <button className="btn" disabled={!store.hasSave()} onClick={() => go("play", diff)}>เล่นต่อ <small>{store.hasSave() ? "มีเซฟ" : "ไม่มีเซฟ"}</small></button>
        <button className="btn" onClick={() => go("play", "infinite")}>โหมดไม่รู้จบ <small>วัฏสงสาร</small></button>
        <div className="row3">
          <button className="btn" onClick={() => go("skin")}>สกินเซียมซี</button>
          <button className="btn" onClick={() => go("settings")}>ตั้งค่า</button>
          <button className="btn" onClick={() => go("stats")}>สถิติ</button>
        </div>
      </div>
    </>
  );
}

function Settings({ back }: { back: () => void }) {
  const [sound, setSound] = useState(store.sound());
  return (
    <>
      <Top back={back} /><h2>ตั้งค่า</h2>
      <div className="card">
        <button className="btn" aria-pressed={sound} onClick={() => { setSound(!sound); store.setSound(!sound); }}>
          เสียง: {sound ? "เปิด" : "ปิด"}
        </button>
      </div>
    </>
  );
}

function Stats({ back }: { back: () => void }) {
  const s = store.stats();
  return (
    <>
      <Top back={back} /><h2>สถิติ</h2>
      <div className="card">
        <div className="stat"><span>รอบที่เล่น</span><b>{s.runs}</b></div>
        <div className="stat"><span>ชนะ</span><b>{s.wins}</b></div>
        <div className="stat"><span>คะแนนสูงสุด</span><b>{s.best}</b></div>
      </div>
      <p className="note">สถิติเก็บในเครื่องนี้เท่านั้น ล้างข้อมูลเบราว์เซอร์แล้วจะหาย สถิติบน chain (จำนวน NFT ที่ได้) จะเพิ่มทีหลังเมื่อต่อ wallet</p>
    </>
  );
}

function Skin({ back }: { back: () => void }) {
  return (
    <>
      <Top back={back} /><h2>สกินเซียมซี</h2>
      <p className="note">ยังไม่เปิดใช้ ร้านสกินด้วย USDT รอที่อยู่ USDT ทางการที่ผู้จัดจะประกาศวันงาน</p>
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
      if (!r.ok) return add("ทิ้งข้อความ: " + r.error);
      const m = r.msg;
      const post = (o: object) => frame.current?.contentWindow?.postMessage(o, location.origin);
      if (m.type === "ready") { post(makeWallet(w.address)); return add("เว็บ → เกม: wallet " + (w.address ?? "(ยังไม่ล็อกอิน)")); }
      if (m.type === "login") { w.login(); return add("เกมขอล็อกอิน"); }
      if (m.type === "start") {
        if (w.enabled && !w.address) return add("ต้องล็อกอินก่อน (เกมจะรอ)");
        // ของจำลองเพื่อทดสอบสะพานเท่านั้น: api/start จริงยังไม่ได้ต่อ
        const runId = "0x" + Array.from(crypto.getRandomValues(new Uint8Array(32)), (b) => b.toString(16).padStart(2, "0")).join("");
        guard.current.issue(runId);
        const seed = crypto.getRandomValues(new Uint32Array(1))[0] || 1;
        post(makeInit({ runId, seed, difficulty: m.difficulty, owned: [] }));
        return add("เว็บ → เกม: init (จำลอง) " + m.difficulty);
      }
      if (m.type === "stage" && !guard.current.acceptStage(m.runId)) return add("ทิ้ง stage ที่ไม่รู้จัก");
      if (m.type === "end") {
        if (!guard.current.acceptEnd(m.runId)) return add("ทิ้ง end ซ้ำ/ไม่รู้จัก");
        store.recordRun(m.result === "win", m.score);
      }
      add("เกม → เว็บ: " + JSON.stringify(m));
    };
    addEventListener("message", onMsg);
    return () => removeEventListener("message", onMsg);
  }, [diff, w.address, w.enabled, w.login]);
  useEffect(() => { frame.current?.contentWindow?.postMessage(makeWallet(w.address), location.origin); }, [w.address]);
  return (
    <>
      <Top back={back} /><h2>เล่น · {diff === "infinite" ? "ไม่รู้จบ" : LABEL[diff]}</h2>
      <p className="note">นี่คือเกมจำลองสำหรับทดสอบสะพาน ตัวเกมจริงจาก GameMaker จะมาแทนที่ รอบและ seed เป็นค่าจำลอง ไม่ได้ออกจาก api/start</p>
      <iframe ref={frame} src="/dev/mock-game.html" title="เกม" />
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
