// สร้าง gamemaker/gml/scr_yom_data.gml จาก src/game-logic/rules.json + ค่าทดสอบข้ามภาษา (JS เป็นตัวตัดสิน)
import { writeFileSync, readFileSync } from "node:fs";
import { RULES, scoreHand, stageParams, rollPlainDrop } from "../src/game-logic/rules.mjs";
import { makeRng } from "../src/game-logic/rng.mjs";

const json = JSON.stringify(RULES).replace(/\\/g, "\\\\").replace(/'/g, "\\'");
const eff = (hell) => (hell < 0 ? [] : RULES.hells[hell].enemy.effects);
const hellArg = (h) => (h < 0 ? "[]" : `global.yom_rules.hells[${h}].enemy.effects`);
const arr = (a) => "[" + a.map((x) => JSON.stringify(x).replace(/"/g, '"')).join(", ") + "]";

const cases = [
  [[1, 2, 1, 3, 1], -1, [], false], [[1, 2, 1, 3, 1], 0, [], false], [[6, 6, 2, 3, 4], -1, ["n4"], false],
  [[6, 6, 2, 3, 4], -1, ["n9"], true], [[2, 2, 2, 4, 6], -1, ["n7", "n1"], false], [[1, 1, 1, 2, 3], -1, ["n6"], false],
  [[2, 3, 4, 5, 6], 2, ["n8"], false], [[4, 4, 4, 4, 4], -1, ["p2", "p3"], false], [[3, 3, 3, 5, 5], -1, ["n3", "n7"], false],
];
let t = "";
for (const [s, h, rel, last] of cases) {
  const r = scoreHand(s, eff(h), rel, last);
  t += `    yom_t(${arr(s)}, ${hellArg(h)}, ${arr(rel)}, ${last}, "${r.hand}", ${r.total});\n`;
}
let sp = "";
for (const h of [0, 3, 5, 7]) for (const rel of [[], ["n5", "n2"]]) {
  const p = stageParams(h, rel);
  sp += `    yom_tp(${h}, ${arr(rel)}, ${p.hands}, ${p.shakes}, ${p.maxHold});\n`;
}
const rng = makeRng(4821); const drops = []; for (let s = 1; s <= 7; s++) drops.push(rollPlainDrop(rng, s) ?? "");
const out = `// scr_yom_data — ***สร้างอัตโนมัติจาก src/game-logic/rules.json ด้วย npm run gen:gml ห้ามแก้ไฟล์นี้ตรงๆ***
// (Script asset) ใส่ใน GameMaker ชื่อ scr_yom_data เรียก yom_data_init() ตอนเริ่มเกม
function yom_data_init() {
    global.yom_rules = json_parse('${json}');
}

// ค่าทดสอบ: JS เป็นตัวคำนวณ GML ต้องได้เท่ากัน เรียก yom_rules_selftest() ดู Output ต้องเห็น "YOM RULES SELFTEST OK"
function yom_rules_selftest() {
    global.yom_bad = 0; // ฟังก์ชันซ้อนใน GML ไม่เห็นตัวแปร local ของฟังก์ชันนอก จึงใช้ตัวแปร global
    var yom_t = function(_s, _en, _rel, _last, _hand, _total) {
        var r = yom_score_hand(_s, _en, _rel, _last);
        if (r.hand != _hand || r.total != _total) { global.yom_bad++; show_debug_message("FAIL score " + json_stringify(_s) + " got " + r.hand + "/" + string(r.total) + " want " + _hand + "/" + string(_total)); }
    };
    var yom_tp = function(_h, _rel, _hands, _shakes, _hold) {
        var p = yom_stage_params(_h, _rel);
        if (p.hands != _hands || p.shakes != _shakes || p.max_hold != _hold) { global.yom_bad++; show_debug_message("FAIL stage params hell " + string(_h)); }
    };
${t}${sp}    // relic ธรรมดาที่ดรอปจาก seed 4821 ผ่านขุม 1..7 (ว่าง = ไม่ได้)
    yom_rng_seed(4821);
    var want = ${arr(drops)};
    for (var i = 0; i < 7; i++) {
        var got = yom_roll_plain_drop(i + 1);
        if (got != want[i]) { global.yom_bad++; show_debug_message("FAIL drop stage " + string(i + 1) + " got '" + got + "' want '" + want[i] + "'"); }
    }
    show_debug_message(global.yom_bad == 0 ? "YOM RULES SELFTEST OK" : "YOM RULES SELFTEST FAILED: " + string(global.yom_bad));
    return global.yom_bad == 0;
}
`;
writeFileSync(new URL("../gamemaker/gml/scr_yom_data.gml", import.meta.url), out);
console.log("wrote scr_yom_data.gml", out.length, "bytes; drops:", JSON.stringify(drops));
