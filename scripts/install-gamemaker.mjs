// ติดตั้งไฟล์ GML ลงโปรเจกต์ GameMaker โดยตรง (สร้าง Script/Object/Room ให้กด Run ได้ทันที)
// ใช้: node scripts/install-gamemaker.mjs "/path/to/Loss and Woe"   (ปิด GameMaker ก่อน ไม่งั้นมันอาจเขียนทับ)
// รันซ้ำได้: ก๊อป GML ทับของเดิม ไม่ซ้ำ asset ที่ลงทะเบียนไปแล้ว
import { readFileSync, writeFileSync, mkdirSync, existsSync, readdirSync } from "node:fs";
import { join } from "node:path";
const proj = process.argv[2] || join(process.env.HOME, "GameMakerProjects/Loss and Woe");
const src = new URL("../gamemaker/gml/", import.meta.url).pathname;
const yypPath = join(proj, "Loss and Woe.yyp");
const parent = `{"name":"Loss and Woe","path":"Loss and Woe.yyp",}`;
const SCRIPTS = ["scr_yom_rng", "scr_yom_data", "scr_yom_score", "scr_yom_art", "scr_yom_sprites", "scr_yom_ui", "scr_yom_bridge", "scr_yom_web_stub"];
const EVENTS = { Create: [0, 0, "Create_0.gml"], Step: [3, 0, "Step_0.gml"], Draw: [8, 0, "Draw_0.gml"] };
const OBJECTS = { obj_yom_bridge: ["Create", "Step"], obj_yom_app: ["Create", "Step", "Draw"], obj_yom_play: ["Create", "Step", "Draw"] };
let yyp = readFileSync(yypPath, "utf8");
const register = (name, path) => {
  if (yyp.includes(`"name":"${name}","path":"${path}"`)) return;
  yyp = yyp.replace(`"resources":[\n`, `"resources":[\n    {"id":{"name":"${name}","path":"${path}",},},\n`);
};
for (const n of SCRIPTS) {
  const dir = join(proj, "scripts", n); mkdirSync(dir, { recursive: true });
  writeFileSync(join(dir, `${n}.gml`), readFileSync(join(src, `${n}.gml`), "utf8"));
  writeFileSync(join(dir, `${n}.yy`), `{\n  "$GMScript":"v1",\n  "%Name":"${n}",\n  "isCompatibility":false,\n  "isDnD":false,\n  "name":"${n}",\n  "parent":${parent},\n  "resourceType":"GMScript",\n  "resourceVersion":"2.0",\n}`);
  register(n, `scripts/${n}/${n}.yy`);
}
for (const [n, evs] of Object.entries(OBJECTS)) {
  const dir = join(proj, "objects", n); mkdirSync(dir, { recursive: true });
  const list = [];
  for (const e of evs) {
    const [type, num, file] = EVENTS[e];
    writeFileSync(join(dir, file), readFileSync(join(src, "events", `${n}.${e}.gml`), "utf8"));
    list.push(`    {"$GMEvent":"v1","%Name":"","collisionObjectId":null,"eventNum":${num},"eventType":${type},"isDnD":false,"name":"","resourceType":"GMEvent","resourceVersion":"2.0",},`);
  }
  writeFileSync(join(dir, `${n}.yy`), `{\n  "$GMObject":"",\n  "%Name":"${n}",\n  "eventList":[\n${list.join("\n")}\n  ],\n  "managed":true,\n  "name":"${n}",\n  "overriddenProperties":[],\n  "parent":${parent},\n  "parentObjectId":null,\n  "persistent":false,\n  "physicsAngularDamping":0.1,\n  "physicsDensity":0.5,\n  "physicsFriction":0.2,\n  "physicsGroup":1,\n  "physicsKinematic":false,\n  "physicsLinearDamping":0.1,\n  "physicsObject":false,\n  "physicsRestitution":0.1,\n  "physicsSensor":false,\n  "physicsShape":1,\n  "physicsShapePoints":[],\n  "physicsStartAwake":true,\n  "properties":[],\n  "resourceType":"GMObject",\n  "resourceVersion":"2.0",\n  "solid":false,\n  "spriteId":null,\n  "spriteMaskId":null,\n  "visible":true,\n}`);
  register(n, `objects/${n}/${n}.yy`);
}
writeFileSync(yypPath, yyp);
// วาง bridge ก่อน แล้วตามด้วย app (ลำดับสร้าง)
const roomPath = join(proj, "rooms/Room1/Room1.yy");
let room = readFileSync(roomPath, "utf8");
if (!room.includes("inst_yom_app")) {
  const inst = (id, obj) => `{"$GMRInstance":"v1","%Name":"${id}","colour":4294967295,"frozen":false,"hasCreationCode":false,"ignore":false,"imageIndex":0,"imageSpeed":1.0,"inheritCode":false,"inheritedItemId":null,"inheritItemSettings":false,"isDnd":false,"name":"${id}","objectId":{"name":"${obj}","path":"objects/${obj}/${obj}.yy",},"properties":[],"resourceType":"GMRInstance","resourceVersion":"2.0","rotation":0.0,"scaleX":1.0,"scaleY":1.0,"x":0.0,"y":0.0,}`;
  room = room.replace(`"instanceCreationOrder":[],`, `"instanceCreationOrder":[\n    {"name":"inst_yom_bridge","path":"rooms/Room1/Room1.yy",},\n    {"name":"inst_yom_app","path":"rooms/Room1/Room1.yy",},\n  ],`)
    .replace(`"instances":[],`, `"instances":[\n      ${inst("inst_yom_bridge", "obj_yom_bridge")},\n      ${inst("inst_yom_app", "obj_yom_app")},\n    ],`)
;
}
// ห้องแนวนอน 1280 x 720 (เต็มจอแบบ 16:9)
room = room.replace(/"Height":\d+,/, `"Height":720,`).replace(/"Width":\d+,/, `"Width":1280,`);
writeFileSync(roomPath, room);
// HTML5: ชื่อแท็บ + จัด canvas กึ่งกลาง (เกมขยาย canvas ตามหน้าต่างเองใน obj_yom_app)
const h5Path = join(proj, "options/html5/options_html5.yy");
if (existsSync(h5Path)) {
  writeFileSync(h5Path, readFileSync(h5Path, "utf8")
    .replace(/"option_html5_browser_title":"[^"]*",/, `"option_html5_browser_title":"Loss and Woe",`)
    .replace(`"option_html5_centregame":false,`, `"option_html5_centregame":true,`));
}
console.log("installed", SCRIPTS.length, "scripts,", Object.keys(OBJECTS).length, "objects into", proj);
