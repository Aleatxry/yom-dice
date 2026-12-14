import { test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync, existsSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { dirname, join } from "node:path";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const cfg = JSON.parse(readFileSync(join(root, "src/game-logic/charms.json"), "utf8"));

test("config has exactly token IDs 1–10 in order", () => {
  assert.deepEqual(cfg.charms.map((c) => c.id), [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]);
});

test("rarity split matches the spec: 5 common, 3 rare, 2 legendary", () => {
  const count = (r) => cfg.charms.filter((c) => c.rarity === r).length;
  assert.equal(count("common"), 5);
  assert.equal(count("rare"), 3);
  assert.equal(count("legendary"), 2);
  assert.equal(cfg.rarityOdds.common + cfg.rarityOdds.rare + cfg.rarityOdds.legendary, 100);
});

test("every metadata file exists, parses, and matches its charm", () => {
  for (const c of cfg.charms) {
    const file = join(root, "public/metadata", `${c.id}.json`);
    assert.ok(existsSync(file), `missing ${c.id}.json`);
    const m = JSON.parse(readFileSync(file, "utf8"));
    assert.equal(m.name, c.nameEn, `name mismatch for ${c.id}`);
    assert.ok(!/[\u0E00-\u0E7F]/.test(JSON.stringify(m)), `Thai text left in ${c.id}.json`);
    assert.equal(m.properties.charm_id, c.id);
    assert.equal(m.properties.rarity, c.rarity);
    assert.match(m.image, new RegExp(`/metadata/img/${c.id}\\.svg$`));
    assert.ok(existsSync(join(root, "public/metadata/img", `${c.id}.svg`)), `missing img ${c.id}.svg`);
  }
});
