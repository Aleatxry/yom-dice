yom_colors_init();
yom_load_prefs();
yom_apply_fullscreen();
screen = "menu";        // menu | settings | stats | skin | waiting
wait_t = 0;
tm = 0;
web_w = 0; web_h = 0;   // ขนาดหน้าต่างเบราว์เซอร์ล่าสุด (HTML5)

start_run = function(_d) {
    global.yom_diff = _d; yom_save_prefs();
    if (global.yom_is_web) {
        // ขอเว็บออก runId/seed จริง (เว็บจะตอบ init เมื่อผู้เล่นล็อกอินแล้ว)
        global.yom_ready = false;
        yom_send(json_stringify({ type: "start", difficulty: _d }));
        screen = "waiting"; wait_t = 0;
    } else {
        // ทดสอบใน GameMaker: ข้ามเว็บ ใช้ seed สุ่ม (โชว์บนจอเล่น)
        screen = "menu";
        instance_create_depth(0, 0, -10, obj_yom_play);
    }
};
