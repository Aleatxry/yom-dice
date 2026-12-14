// เทสต์ gen-sprites: ข้อมูล run-length ต้องสร้างภาพเดิมได้ครบทุกพิกเซล และเส้นขอบอยู่นอกตัวเท่านั้น
import { test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { decodePng, encodeSprite, decodeRuns } from "./gen-sprites.mjs";

const dir = new URL("../gamemaker/art/enemies/", import.meta.url).pathname;
const manifest = JSON.parse(readFileSync(dir + "manifest.json", "utf8"));

for (const [name, m] of Object.entries(manifest)) {
  test(`sprite round trip: ${name}`, () => {
    const { w, h, px } = decodePng(readFileSync(dir + m.file));
    const s = encodeSprite(name, m.file, m.fly);
    const img = new Array(s.W * s.H).fill(-1);
    for (const [x, y, len, c] of decodeRuns(s.runs)) for (let k = 0; k < len; k++) { assert.equal(img[y * s.W + x + k], -1, "runs overlap"); img[y * s.W + x + k] = c; }
    for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
      const i = (y * w + x) * 4, got = img[(y + 1) * s.W + x + 1];
      if (px[i + 3] === 0) assert.ok(got === -1 || got === 0, `clear pixel ${x},${y} must stay clear or be outline`);
      else assert.deepEqual(s.pal[got], [px[i], px[i + 1], px[i + 2]], `pixel ${x},${y}`);
    }
  });
}
