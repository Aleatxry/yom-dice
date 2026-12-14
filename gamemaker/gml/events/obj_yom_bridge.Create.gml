global.yom_ready = false;
global.yom_addr = "";
global.yom_is_web = (os_browser != browser_not_a_browser) && (yom_in_frame() == 1); // เปิด export ตรงๆ (ไม่ฝังเว็บ) = โหมดทดสอบ
yom_data_init();                          // โหลดกติกาจาก scr_yom_data
yom_rng_selftest();                       // ดูผลใน Output ต้องเห็น "YOM RNG SELFTEST OK"
yom_rules_selftest();                     // และ "YOM RULES SELFTEST OK"
if (global.yom_is_web) {
    yom_send(json_stringify({ type: "ready" }));
}
