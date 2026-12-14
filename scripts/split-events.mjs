// แยกไฟล์ obj_*.gml ตามหัวข้อ "// ===== X event =====" เป็นไฟล์ย่อยใน gamemaker/gml/events/ เพื่อก๊อปวางทีละ event
import { readFileSync, writeFileSync, mkdirSync, readdirSync, rmSync } from "node:fs";
const dir = new URL("../gamemaker/gml/", import.meta.url);
const out = new URL("../gamemaker/gml/events/", import.meta.url);
rmSync(out, { recursive: true, force: true }); mkdirSync(out, { recursive: true });
for (const f of readdirSync(dir).filter((f) => f.startsWith("obj_") && f.endsWith(".gml"))) {
  const name = f.replace(".gml", "");
  const parts = readFileSync(new URL(f, dir), "utf8").split(/^\/\/ ===== (\w+) event =====\s*$/m);
  for (let i = 1; i < parts.length; i += 2) {
    const file = `${name}.${parts[i]}.gml`;
    writeFileSync(new URL(file, out), parts[i + 1].replace(/^\n+/, "").trimEnd() + "\n");
    console.log(file);
  }
}
