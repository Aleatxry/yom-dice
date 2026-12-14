// obj_yom_bridge — วาง object นี้ไว้ในห้องแรก (persistent) แยกเป็น event ตามหัวข้อ

// ===== Create event =====
global.yom_ready = false;
global.yom_addr = "";
global.yom_is_web = (os_browser != browser_not_a_browser) && (yom_in_frame() == 1); // เปิด export ตรงๆ (ไม่ฝังเว็บ) = โหมดทดสอบ
yom_data_init();                          // โหลดกติกาจาก scr_yom_data
yom_rng_selftest();                       // ดูผลใน Output ต้องเห็น "YOM RNG SELFTEST OK"
yom_rules_selftest();                     // และ "YOM RULES SELFTEST OK"
if (global.yom_is_web) {
    yom_send(json_stringify({ type: "ready" }));
}

// ===== Step event =====
if (global.yom_is_web) {
    var t = yom_poll();
    if (t != "") {
        var m = json_parse(t);
        if (m.type == "wallet") {
            global.yom_addr = is_string(m.address) ? m.address : "";   // "" = ยังไม่ล็อกอิน
        }
        if (m.type == "init") {
            global.run_id     = m.runId;
            global.difficulty = m.difficulty;
            global.owned      = m.owned;
            global.yom_seed0  = m.seed;        // เก็บไว้ส่งกลับตอนจบรอบ
            yom_rng_seed(m.seed);
            global.yom_ready = true;       // เริ่มรอบได้
        }
    }
}
