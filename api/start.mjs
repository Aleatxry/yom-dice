// POST /api/start  { player, difficulty }  →  { runId, seed, difficulty, issuedAt }
import { issueRun } from "../src/server/run-token.mjs";

export default function handler(req, res) {
  if (req.method !== "POST") return res.status(405).json({ error: "method" });
  const secret = process.env.RUN_SECRET;
  if (!secret) return res.status(500).json({ error: "server-not-configured" });
  try {
    const { player, difficulty } = req.body ?? {};
    return res.status(200).json(issueRun({ secret, player, difficulty }));
  } catch (e) {
    return res.status(400).json({ error: String(e.message) });
  }
}
