# คู่มือสะพานเกม GameMaker ↔ หน้าเว็บ (สำหรับคนทำเกม)

เกมของเราฝังอยู่ในหน้าเว็บ (iframe) เกมคุยกับเว็บผ่านข้อความ JSON 2 ทาง เกมไม่ต้องรู้เรื่อง wallet หรือ chain เลย

## ติดตั้ง (ครั้งเดียว)
1. ใน GameMaker: คลิกขวาที่ Extensions → Create Extension ตั้งชื่อ `YomBridge`
2. Add file → เลือก `gamemaker/yom_bridge.js` ใน repo (ไฟล์นี้ใช้กับ export HTML5 เท่านั้น)
3. เพิ่ม function 2 ตัวในหน้า Extension (ชื่อ External name ต้องตรงกับชื่อ function):
   - `yom_in_frame()` คืนค่า number (1 = ถูกฝังในหน้าเว็บ, 0 = เปิดตรงๆ)
   - `yom_poll()` คืนค่า string
   - `yom_send(json)` รับ string 1 ตัว คืนค่า number
4. ตั้ง Target เป็น HTML5 เท่านั้น (บน Windows/Mac ที่ไม่ใช่เว็บ function จะไม่มี ให้ครอบด้วย `if (os_browser != browser_not_a_browser)`)

> ผมยังไม่ได้ทดสอบกับ export จริงของ GameMaker LTS 2026.1 วิธีลง extension ข้างบนเขียนจากความรู้ทั่วไป ถ้าเมนูไม่ตรง ให้ดูคู่มือ GameMaker ส่วน JavaScript extensions แล้วบอกให้ผมปรับ

## รับข้อความ (เขียนใน Step event ของ object ควบคุมเกม)
```gml
var t = yom_poll();
if (t != "") {
    var m = json_parse(t);
    if (m.type == "init") {
        global.run_id     = m.runId;       // string ส่งกลับตอนจบ ห้ามแก้
        global.seed       = m.seed;        // ใช้เป็นค่าเริ่มของตัวสุ่ม xorshift32
        global.difficulty = m.difficulty;  // "easy" | "normal" | "hard" | "infinite"
        global.owned      = m.owned;       // array ID เครื่องราง NFT ที่ผู้เล่นมี (1-10)
        // เริ่มรอบได้
    }
}
```

## ส่งข้อความ
```gml
// 1) ตอนเกมโหลดเสร็จ (ครั้งเดียว) เว็บจะตอบด้วย init
yom_send(json_stringify({ type: "ready" }));

// 2) ทุกครั้งที่ผ่านด่าน
yom_send(json_stringify({ type: "stage", runId: global.run_id, stage: 3, score: 1210 }));

// 3) จบรอบ (ชนะหรือแพ้)
yom_send(json_stringify({
    type: "end", runId: global.run_id, result: "win",   // หรือ "lose"
    seed: global.seed, stage: 8, score: 2980,
    actions: [6, 3, 0]   // array ของจำนวนเต็มเท่านั้น รูปแบบรอการตกลงกติกา
}));
```

## ข้อควรรู้
- `stage` = เลขขุม ต้อง 1–8 (1 ขุม = 10 ด่าน แต่รายงานเป็นเลขขุมเท่านั้น: `stage` message ส่งเมื่อจบขุม, `end` ส่งเลขขุมที่ไปถึง), `score` เป็นจำนวนเต็ม ไม่ติดลบ, `actions` เป็นจำนวนเต็มทั้งหมด ไม่เกิน 5,000 ตัว ถ้าผิด หน้าเว็บจะทิ้งข้อความ
- **ห้ามใช้ `irandom`/`random` ของ GameMaker** สำหรับทอยเต๋า ใช้ xorshift32 จาก seed ตามเล่มกติกา บท 09 (seed 4821 ต้องได้หน้าเต๋า 1,6,6,4,2)
- `actions` คือบันทึกการเล่นให้ backend เล่นซ้ำตรวจผล รูปแบบยังไม่ล็อก ต้องรอกติกาก่อน
- ผู้เล่นปลอมข้อความได้เสมอ ผลจริงตัดสินที่ backend ไม่ใช่ที่เกม

## ทดสอบโดยไม่ต้องมี chain
รัน `npm run sync:bridge` แล้วเปิด `public/dev/host.html` ผ่านเซิร์ฟเวอร์ในเครื่อง (เช่น `cd public && python3 -m http.server 8765` แล้วเข้า `http://localhost:8765/dev/host.html`) กดปุ่มในเกมจำลองแล้วดู log ถ้า log ขึ้นข้อความจากเกม แสดงว่าสะพานฝั่งเว็บทำงาน
