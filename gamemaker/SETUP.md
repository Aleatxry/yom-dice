# เริ่มโปรเจกต์ GameMaker (ทำครั้งเดียว)

> ผมเปิด GameMaker ไม่ได้ ชื่อเมนูด้านล่างเขียนจากความรู้ทั่วไป ถ้าไม่ตรงกับ LTS 2026 ให้บอกผมว่าเห็นอะไร

1. **สร้างโปรเจกต์:** New → เลือกแบบ **GML Code** (ไม่ใช่ GML Visual) ชื่อ `yom-dice-game` เก็บไว้ใน `~/` ห้ามเก็บใน Desktop/Documents (iCloud จะเอาไฟล์ออกจากเครื่อง)
2. **ทำ repo แยกสำหรับเกม** (`yom-dice-game`, private) แล้วใช้ `.gitignore-gamemaker.txt` เป็น `.gitignore` commit ก่อนแก้อะไร
3. **ห้อง (Room):** ตั้งขนาด 360 × 720 แนวตั้ง (ตรงกับ mockup)
4. **ปิดการเบลอภาพ:** ใน Game Options ปิดตัวเลือกทำนอง "interpolate colours between pixels / texture filtering" ไม่งั้น pixel art จะเบลอ
5. **ตั้งชื่อ asset เป็นระบบ:** `spr_` ภาพ, `obj_` object, `scr_` script, `rm_` ห้อง เช่น `spr_stick`, `obj_stick`, `scr_yom_rng`
6. **วาง script:** สร้าง Script ชื่อ `scr_yom_rng` แล้ววางเนื้อหา `gml/scr_yom_rng.gml` ทำเช่นเดียวกับ `scr_yom_bridge`
7. **Extension:** ทำตาม `docs/GAMEMAKER_BRIDGE.md` (ลง `yom_bridge.js`)
8. **obj_yom_bridge:** สร้าง object, ตั้ง Persistent, วางโค้ด Create/Step จาก `gml/obj_yom_bridge.gml` ใส่ใน room แรก
9. **ทดสอบแรก:** กด Run ดูช่อง Output ต้องเห็น `YOM RNG SELFTEST OK` ถ้าขึ้น FAIL ให้ส่งข้อความมาให้ผม ห้ามไปแก้ตัวสุ่มเอง
10. **ลอง export HTML5** แล้วเปิดผ่านหน้า `npm run dev` ของ repo เว็บ (วางไฟล์ export ที่ `public/game/`) เพื่อดูว่า `ready` กับ `init` ไปมาได้

## จอเล่น (obj_yom_play)
11. **ฟอนต์:** เกมเป็นภาษาอังกฤษทั้งหมดแล้ว สร้าง Font asset ชื่อ `fnt_main` (ต้องชื่อนี้ ไม่ใช่ fnt_th) เลือกฟอนต์พิกเซล เช่น **Pixelify Sans** (ฟรีจาก Google Fonts ติดตั้งในเครื่องก่อน) ขนาด 16 ช่วงตัวอักษรเริ่มต้น (ASCII 32-126) พอ ไม่ต้องเพิ่มช่วงไทยแล้ว
12. สร้าง Script `scr_yom_score` วางเนื้อหา `gml/scr_yom_score.gml`
13. สร้าง Object `obj_yom_play` วางโค้ด Create/Step/Draw จาก `gml/obj_yom_play.gml` ใส่ในห้องเดียวกับ `obj_yom_bridge` (bridge ต้องอยู่ก่อน play ในลำดับ instance)
14. กด Run ในโหมดปกติ เกมจะเริ่มเองด้วย seed 4821 ไม้ชุดแรกต้องเป็น **1, 6, 6, 4, 2** แตะก้านเพื่อค้างไว้ ปุ่ม "ตีมือ" และ "เขย่าใหม่" ใช้ได้
15. ภาพจริงมาทีหลัง: ในโค้ดมีบรรทัดคอมเมนต์บอกจุดที่เปลี่ยนสี่เหลี่ยมเป็น `draw_sprite`

## เมนูและเนื้อหาทั้งหมดใน GameMaker (obj_yom_app)
16. สร้าง Script `scr_yom_ui` วางเนื้อหา `gml/scr_yom_ui.gml` (ปุ่ม สี และเก็บค่าตั้งค่า/สถิติลงเครื่อง)
17. สร้าง Object `obj_yom_app` ตั้ง Persistent วางโค้ด Create/Step/Draw จาก `gml/obj_yom_app.gml` ใส่ในห้องแรก **ถัดจาก** `obj_yom_bridge` (ไม่ต้องใส่ `obj_yom_play` ในห้อง app สร้างให้เองตอนกดเริ่ม)
18. สิ่งที่ยังอยู่บนเว็บ: ล็อกอิน Privy, mint/เซ็นรับรอง, ตารางอันดับ เกมขอผ่านสะพาน (`login`, `start`) เว็บตอบกลับด้วย `wallet` และ `init`
19. **ผมยังไม่ได้ทดสอบ** `ini_open` ใน export HTML5 จริง ถ้าตั้งค่า/สถิติหายหลังรีเฟรช แจ้งผม

## กติกาแบบข้อมูล (rules.json → GML) **อัปเดตล่าสุด**
20. สร้าง Script `scr_yom_data` วางเนื้อหา `gml/scr_yom_data.gml` (**สร้างอัตโนมัติ ห้ามแก้ตรงๆ**) และแทนที่ `scr_yom_score` ด้วยเวอร์ชันใหม่ (เครื่องคิดแต้มอ่านกติกาจากข้อมูล)
21. กติกาทั้งหมด (ตารางมือ เป้าแต้ม ศัตรู เอฟเฟกต์ relic) อยู่ที่ `src/game-logic/rules.json` ที่เดียว แก้แล้วรัน `npm run gen:gml` เพื่อสร้าง `scr_yom_data.gml` ใหม่ แล้วก๊อปไปวางทับใน GameMaker
22. ตอนกด Run ดู Output ต้องเห็น **`YOM RNG SELFTEST OK`** และ **`YOM RULES SELFTEST OK`** ถ้าอันหลังขึ้น FAIL ส่งข้อความมาให้ผม (แปลว่า GML คิดแต้มไม่ตรงกับ JS ของ backend ซึ่งจะทำให้ claim ถูกปฏิเสธ)
23. `obj_yom_bridge` ต้องเรียก `yom_data_init()` ก่อน (มีในโค้ดแล้ว) ลำดับในห้อง: bridge → app
