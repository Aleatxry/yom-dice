export type GameMsg =
  | { type: "ready" }
  | { type: "stage"; runId: string; stage: number; score: number }
  | { type: "end"; runId: string; result: "win" | "lose"; seed: number; stage: number; score: number; actions: number[] };
export const PROTOCOL: 1;
export function makeInit(a: { runId: string; seed: number; difficulty: string; owned: number[] }): object;
export function parseGameMessage(d: unknown): { ok: true; msg: GameMsg } | { ok: false; error: string };
export function validInit(m: { runId: string; seed: number; difficulty: string; owned: number[] }): boolean;
