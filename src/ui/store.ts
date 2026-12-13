// เก็บค่าในเครื่อง (localStorage) ใช้ try/catch เพราะบางเบราว์เซอร์/โหมดส่วนตัวห้ามเขียน
export type Difficulty = "easy" | "normal" | "hard" | "infinite";
const get = (k: string) => { try { return localStorage.getItem(k); } catch { return null; } };
const set = (k: string, v: string) => { try { localStorage.setItem(k, v); } catch { /* ignore */ } };
export const store = {
  sound: () => get("yom.sound") !== "off",
  setSound: (on: boolean) => set("yom.sound", on ? "on" : "off"),
  difficulty: (): Difficulty => (["easy", "normal", "hard"].includes(get("yom.diff") ?? "") ? (get("yom.diff") as Difficulty) : "normal"),
  setDifficulty: (d: Difficulty) => set("yom.diff", d),
  hasSave: () => get("yom.save") !== null,
  stats: () => ({ runs: Number(get("yom.runs") ?? 0), wins: Number(get("yom.wins") ?? 0), best: Number(get("yom.best") ?? 0) }),
  recordRun: (win: boolean, score: number) => {
    const s = store.stats();
    set("yom.runs", String(s.runs + 1));
    if (win) set("yom.wins", String(s.wins + 1));
    if (score > s.best) set("yom.best", String(score));
  },
};
