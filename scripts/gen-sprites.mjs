// gen-sprites.mjs — แปลงภาพศัตรู PNG ของทีม (gamemaker/art/enemies) เป็นโค้ด GML: gamemaker/gml/scr_yom_sprites.gml
// เกมสร้าง sprite จากข้อมูลนี้ตอนใช้ครั้งแรก (yom_enemy_sprite ใน scr_yom_art) และเปลี่ยนสีตามขุมได้ (palette swap)
// จึงไม่ต้องสร้าง sprite asset (.yy) ด้วยมือ  ใช้: node scripts/gen-sprites.mjs
// รองรับ PNG 8 บิต RGB/RGBA ไม่ interlace, ความโปร่งใสต้องเป็น 0 หรือ 255 (pixel art)
import { readFileSync, writeFileSync } from "node:fs";
import { inflateSync } from "node:zlib";
import { pathToFileURL } from "node:url";

const root = new URL("../", import.meta.url).pathname;
const artDir = root + "gamemaker/art/enemies/";

export function decodePng(buf) {
  if (buf.readUInt32BE(0) !== 0x89504e47) throw new Error("not a PNG");
  let off = 8, w = 0, h = 0, depth = 0, ctype = 0, inter = 0;
  const idat = [];
  while (off < buf.length) {
    const len = buf.readUInt32BE(off), type = buf.toString("ascii", off + 4, off + 8), data = buf.subarray(off + 8, off + 8 + len);
    if (type === "IHDR") { w = data.readUInt32BE(0); h = data.readUInt32BE(4); depth = data[8]; ctype = data[9]; inter = data[12]; }
    else if (type === "IDAT") idat.push(data);
    else if (type === "IEND") break;
    off += 12 + len;
  }
  if (depth !== 8 || (ctype !== 6 && ctype !== 2) || inter !== 0) throw new Error(`unsupported PNG (depth ${depth}, colour type ${ctype}, interlace ${inter}): save as 8-bit RGBA`);
  const bpp = ctype === 6 ? 4 : 3, stride = w * bpp, raw = inflateSync(Buffer.concat(idat));
  const out = Buffer.alloc(w * h * 4), prev = Buffer.alloc(stride), cur = Buffer.alloc(stride);
  for (let y = 0; y < h; y++) {
    const f = raw[y * (stride + 1)], line = raw.subarray(y * (stride + 1) + 1, (y + 1) * (stride + 1));
    for (let i = 0; i < stride; i++) {
      const a = i >= bpp ? cur[i - bpp] : 0, b = prev[i], c = i >= bpp ? prev[i - bpp] : 0;
      let v = line[i];
      if (f === 1) v += a; else if (f === 2) v += b; else if (f === 3) v += (a + b) >> 1;
      else if (f === 4) { const p = a + b - c, pa = Math.abs(p - a), pb = Math.abs(p - b), pc = Math.abs(p - c); v += pa <= pb && pa <= pc ? a : pb <= pc ? b : c; }
      cur[i] = v & 255;
    }
    for (let x = 0; x < w; x++) for (let k = 0; k < 4; k++) out[(y * w + x) * 4 + k] = k < bpp ? cur[x * bpp + k] : 255;
    cur.copy(prev);
  }
  return { w, h, px: out };
}

// ตัวเลข 0–90 เป็นอักษร 1 ตัว (# ถึง ~ ข้าม \ ) ฝั่ง GML ถอดด้วย yom_b91
const enc = (v) => { if (v < 0 || v > 90) throw new Error("value out of range " + v); const c = 35 + v; return String.fromCharCode(c >= 92 ? c + 1 : c); };

export function encodeSprite(name, file, fly) {
  const { w, h, px } = decodePng(readFileSync(artDir + file));
  const W = w + 2, H = h + 2;   // ขอบ 1 px รอบภาพไว้วาดเส้นขอบสว่าง
  const grid = new Int16Array(W * H).fill(-1), pal = [[0, 0, 0]], palIx = new Map();   // index 0 = เส้นขอบ (สีคำนวณในเกม)
  let bx0 = W, by0 = H, bx1 = -1, by1 = -1;
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
    const i = (y * w + x) * 4, a = px[i + 3];
    if (a !== 0 && a !== 255) throw new Error(`${file}: semi-transparent pixel at ${x},${y} (alpha ${a}); pixel art must be fully opaque or fully clear`);
    if (a === 0) continue;
    const key = (px[i] << 16) | (px[i + 1] << 8) | px[i + 2];
    if (!palIx.has(key)) { palIx.set(key, pal.length); pal.push([px[i], px[i + 1], px[i + 2]]); }
    grid[(y + 1) * W + x + 1] = palIx.get(key);
    bx0 = Math.min(bx0, x + 1); by0 = Math.min(by0, y + 1); bx1 = Math.max(bx1, x + 1); by1 = Math.max(by1, y + 1);
  }
  if (bx1 < 0) throw new Error(`${file}: image is empty`);
  if (pal.length > 90) throw new Error(`${file}: too many colours (${pal.length - 1}); max 89`);
  const solid = grid.slice();
  for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
    if (solid[y * W + x] !== -1) continue;
    const n = [[1, 0], [-1, 0], [0, 1], [0, -1]].some(([dx, dy]) => { const X = x + dx, Y = y + dy; return X >= 0 && Y >= 0 && X < W && Y < H && solid[Y * W + X] > 0; });
    if (n) grid[y * W + x] = 0;
  }
  let runs = "", nRuns = 0;
  for (let y = 0; y < H; y++) for (let x = 0; x < W; ) {
    const c = grid[y * W + x];
    if (c < 0) { x++; continue; }
    let len = 1; while (x + len < W && grid[y * W + x + len] === c) len++;
    runs += enc(x) + enc(y) + enc(len) + enc(c); nRuns++; x += len;
  }
  return { name, W, H, bx0, by0, bx1, by1, fly: !!fly, pal, runs, nRuns };
}

// ฝั่ง GML ถอดแบบเดียวกัน: yom_b91(byte) = byte - 35 - (byte > 92 ? 1 : 0)
export function decodeRuns(runs) {
  const d = (ch) => { const b = ch.charCodeAt(0); return b - 35 - (b > 92 ? 1 : 0); }, out = [];
  for (let i = 0; i < runs.length; i += 4) out.push([d(runs[i]), d(runs[i + 1]), d(runs[i + 2]), d(runs[i + 3])]);
  return out;
}

export function main() {
const manifest = JSON.parse(readFileSync(artDir + "manifest.json", "utf8"));
const rules = JSON.parse(readFileSync(root + "src/game-logic/rules.json", "utf8"));
const names = new Set(rules.enemies.map((e) => e.name));
for (const n of Object.keys(manifest)) if (!names.has(n)) throw new Error(`manifest name "${n}" is not an enemy in rules.json (renamed?)`);
const sprites = Object.entries(manifest).map(([n, m]) => encodeSprite(n, m.file, m.fly));
const missing = [...names].filter((n) => !manifest[n]);

let gml = `// scr_yom_sprites — สร้างอัตโนมัติด้วย scripts/gen-sprites.mjs จาก gamemaker/art/enemies ห้ามแก้ไฟล์นี้ตรงๆ
// ภาพศัตรูแบบ run-length: ทุก 4 อักษร = x, y, ความยาว, สี (ถอดด้วย yom_b91) สี 0 = เส้นขอบ คำนวณในเกม
function yom_sprite_data_init() {
    global.yom_spr_data = {};
`;
for (const s of sprites) {
  gml += `    global.yom_spr_data[$ ${JSON.stringify(s.name)}] = { w: ${s.W}, h: ${s.H}, bx0: ${s.bx0}, by0: ${s.by0}, bx1: ${s.bx1}, by1: ${s.by1}, fly: ${s.fly}, pal: ${JSON.stringify(s.pal)}, runs: ${JSON.stringify(s.runs)} };\n`;
}
gml += "}\n";
if (/[^\x00-\x7f]/.test(gml.replace(/^\/\/.*$/gm, ""))) throw new Error("non-ASCII in generated GML");
writeFileSync(root + "gamemaker/gml/scr_yom_sprites.gml", gml);
for (const s of sprites) console.log(`${s.name.padEnd(20)} ${s.W}x${s.H} colours ${s.pal.length - 1} runs ${s.nRuns}${s.fly ? " (flying)" : ""}`);
if (missing.length) console.log("no art yet (drawn as the placeholder silhouette):", missing.join(", "));
console.log("wrote gamemaker/gml/scr_yom_sprites.gml");
}

if (import.meta.url === pathToFileURL(process.argv[1]).href) main();
