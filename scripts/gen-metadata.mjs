// สร้าง public/metadata/{1..10}.json + รูปชั่วคราว public/metadata/img/{id}.svg
// จาก src/game-logic/charms.json (แหล่งข้อมูลเดียว)
//
// รัน: SITE_URL=https://<โดเมนเว็บจริง> node scripts/gen-metadata.mjs
// metadata อยู่นอก chain แก้/สร้างใหม่ได้ตลอดโดยไม่ต้อง deploy contract ใหม่
// (contract ชี้มาที่ {baseURI}{id}.json ผ่าน setBaseURI)
import { readFileSync, writeFileSync, mkdirSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { dirname, join } from "node:path";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const { charms } = JSON.parse(readFileSync(join(root, "src/game-logic/charms.json"), "utf8"));

const PLACEHOLDER = "https://REPLACE-WITH-SITE-URL.invalid";
const siteUrl = (process.env.SITE_URL || PLACEHOLDER).replace(/\/$/, "");
if (siteUrl === PLACEHOLDER) {
  console.warn(`! ยังไม่ได้ตั้ง SITE_URL: ลิงก์รูปจะเป็น ${PLACEHOLDER} (ต้องรันใหม่เมื่อรู้โดเมน)`);
}

const RARITY = {
  common: { th: "ธรรมดา", en: "Common", pips: 1 },
  rare: { th: "หายาก", en: "Rare", pips: 2 },
  legendary: { th: "ตำนาน", en: "Legendary", pips: 3 },
};

// รูปชั่วคราว 16×16 pixel ขาวดำ: กรอบ + เลข ID แบบ pixel font 3×5 + จุดบอกความหายาก
// คนออกแบบจะส่ง sprite จริงมาแทนไฟล์เหล่านี้
const DIGITS = {
  0: ["111", "101", "101", "101", "111"],
  1: ["010", "110", "010", "010", "111"],
  2: ["111", "001", "111", "100", "111"],
  3: ["111", "001", "111", "001", "111"],
  4: ["101", "101", "111", "001", "001"],
  5: ["111", "100", "111", "001", "111"],
  6: ["111", "100", "111", "101", "111"],
  7: ["111", "001", "010", "010", "010"],
  8: ["111", "101", "111", "101", "111"],
  9: ["111", "101", "111", "001", "111"],
};

function placeholderSvg(id, rarity) {
  const px = new Set();
  for (let i = 0; i < 16; i++) {
    px.add(`${i},0`); px.add(`${i},15`); px.add(`0,${i}`); px.add(`15,${i}`);
  }
  const digits = String(id).split("");
  const width = digits.length * 4 - 1;
  let x0 = Math.floor((16 - width) / 2);
  for (const d of digits) {
    DIGITS[d].forEach((row, y) =>
      [...row].forEach((c, x) => c === "1" && px.add(`${x0 + x},${y + 4}`))
    );
    x0 += 4;
  }
  const pips = RARITY[rarity].pips;
  const pipStart = Math.floor((16 - (pips * 2 - 1)) / 2);
  for (let i = 0; i < pips; i++) px.add(`${pipStart + i * 2},12`);

  const rects = [...px]
    .map((p) => p.split(",").map(Number))
    .map(([x, y]) => `<rect x="${x}" y="${y}" width="1" height="1"/>`)
    .join("");
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 16 16" width="512" height="512" shape-rendering="crispEdges"><title>placeholder charm ${id}</title><rect width="16" height="16" fill="#000"/><g fill="#fff">${rects}</g></svg>\n`;
}

const outDir = join(root, "public/metadata");
mkdirSync(join(outDir, "img"), { recursive: true });

for (const c of charms) {
  const r = RARITY[c.rarity];
  if (!r) throw new Error(`rarity ไม่รู้จัก: ${c.rarity} (id ${c.id})`);
  writeFileSync(join(outDir, "img", `${c.id}.svg`), placeholderSvg(c.id, c.rarity));
  const meta = {
    name: `${c.name} (${c.nameEn})`,
    description: `เครื่องรางจากเกม ทอยชะตา พญายม: ${c.ability}\n${c.abilityEn}`,
    image: `${siteUrl}/metadata/img/${c.id}.svg`,
    external_url: siteUrl,
    attributes: [
      { trait_type: "Rarity", value: r.en },
      { trait_type: "ความหายาก", value: r.th },
      { trait_type: "Ability", value: c.abilityEn },
    ],
    properties: { charm_id: c.id, rarity: c.rarity, art: "placeholder" },
  };
  writeFileSync(join(outDir, `${c.id}.json`), JSON.stringify(meta, null, 2) + "\n");
}
console.log(`สร้าง ${charms.length} ไฟล์ใน public/metadata (SITE_URL=${siteUrl})`);
