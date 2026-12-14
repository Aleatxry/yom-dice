// obj_yom_app — ตัวควบคุมหลัก: เมนู ตั้งค่า สถิติ สกิน ตัวเดียว วางในห้องแรก (Persistent)
// ลำดับสร้างใน room: obj_yom_bridge ก่อน แล้ว obj_yom_app

// ===== Create event =====
yom_colors_init();
yom_load_prefs();
screen = "menu";        // menu | settings | stats | skin | waiting
wait_t = 0;

start_run = function(_d) {
    global.yom_diff = _d; yom_save_prefs();
    if (global.yom_is_web) {
        // ขอเว็บออก runId/seed จริง (เว็บจะตอบ init เมื่อผู้เล่นล็อกอินแล้ว)
        global.yom_ready = false;
        yom_send(json_stringify({ type: "start", difficulty: _d }));
        screen = "waiting"; wait_t = 0;
    } else {
        // ทดสอบใน GameMaker: ข้ามเว็บ ใช้ seed 4821
        screen = "menu";
        instance_create_depth(0, 0, -10, obj_yom_play);
    }
};

// ===== Step event =====
if (screen == "waiting") {
    wait_t++;
    if (global.yom_ready) { screen = "menu"; instance_create_depth(0, 0, -10, obj_yom_play); }
    else if (wait_t > room_speed * 20) { screen = "menu"; } // 20 วินาทีแล้วเว็บไม่ตอบ (เช่น ไม่ได้ล็อกอิน) กลับเมนู
}

// ===== Draw event =====
if (instance_exists(obj_yom_play)) exit;   // ตอนเล่น จอเล่นวาดเอง
draw_set_font(fnt_th);
draw_set_color(global.c_bg); draw_rectangle(0, 0, 360, 720, false);
draw_set_halign(fa_left); draw_set_valign(fa_top);

// แถบบน: สถานะล็อกอิน (เกมไม่ล็อกอินเอง ขอเว็บเปิดหน้าล็อกอิน)
var addr = variable_global_exists("yom_addr") ? global.yom_addr : "";
if (global.yom_is_web) {
    if (addr == "") {
        if (yom_btn(16, 12, 150, 48, "ล็อกอิน", "", true)) yom_send(json_stringify({ type: "login" }));
    } else {
        draw_set_color(global.c_dim); draw_text(16, 22, yom_short_addr(addr));
    }
} else {
    draw_set_color(global.c_dim); draw_text(16, 22, "โหมดทดสอบ (ไม่ผ่านเว็บ)");
}
draw_set_halign(fa_right); draw_set_color(global.c_dim);
draw_text(344, 22, "KUB Chain"); draw_set_halign(fa_left);

if (screen == "menu") {
    draw_set_halign(fa_center);
    draw_set_color(global.c_hi);
    draw_text_transformed(180, 90, "ทอยชะตา\nพญายม", 2, 2, 0);
    draw_set_color(global.c_ember); draw_text(180, 190, "YOM'S FORTUNE");
    draw_set_halign(fa_left);

    var names = ["easy", "normal", "hard"], labels = ["ง่าย", "ปกติ", "ยาก"];
    for (var i = 0; i < 3; i++) {
        var x1 = 16 + i * 112;
        if (yom_seg(x1, 340, x1 + 104, 388, labels[i], global.yom_diff == names[i])) { global.yom_diff = names[i]; yom_save_prefs(); }
    }
    if (yom_btn(16, 400, 344, 456, "เริ่มเกม", "เนื้อเรื่อง 8 ขุม", true)) start_run(global.yom_diff);
    yom_btn(16, 464, 344, 520, "เล่นต่อ", "ยังไม่เปิดใช้", false);            // ระบบเซฟ รอกติกา
    if (yom_btn(16, 528, 344, 584, "โหมดไม่รู้จบ", "วัฏสงสาร", true)) start_run("infinite");
    if (yom_btn(16, 596, 112, 652, "สกิน", "", true))    screen = "skin";
    if (yom_btn(132, 596, 228, 652, "ตั้งค่า", "", true)) screen = "settings";
    if (yom_btn(248, 596, 344, 652, "สถิติ", "", true))   screen = "stats";
}
else if (screen == "waiting") {
    draw_set_halign(fa_center); draw_set_color(global.c_hi);
    draw_text(180, 330, "กำลังขอรอบจากเว็บ…");
    draw_set_color(global.c_dim);
    draw_text(180, 360, (variable_global_exists("yom_addr") && global.yom_addr != "") ? "รอสักครู่" : "ต้องล็อกอินก่อน (ปุ่มด้านบน)");
    draw_set_halign(fa_left);
    if (yom_btn(16, 596, 344, 652, "ยกเลิก", "", true)) screen = "menu";
}
else {
    // หน้าย่อย: ตั้งค่า / สถิติ / สกิน
    draw_set_color(global.c_hi);
    if (screen == "settings") {
        draw_text(16, 80, "ตั้งค่า");
        if (yom_btn(16, 120, 344, 176, "เสียง: " + (global.yom_sound ? "เปิด" : "ปิด"), "", true)) {
            global.yom_sound = global.yom_sound ? 0 : 1; audio_master_gain(global.yom_sound); yom_save_prefs();
        }
    } else if (screen == "stats") {
        draw_text(16, 80, "สถิติ");
        draw_set_color(global.c_dim);
        draw_text(16, 130, "รอบที่เล่น: " + string(global.yom_runs));
        draw_text(16, 164, "ชนะ: " + string(global.yom_wins));
        draw_text(16, 198, "คะแนนสูงสุด: " + string(global.yom_best));
        draw_text_ext(16, 250, "สถิติเก็บในเครื่องนี้เท่านั้น ล้างข้อมูลเบราว์เซอร์แล้วจะหาย", 24, 328);
    } else if (screen == "skin") {
        draw_text(16, 80, "สกินเซียมซี");
        draw_set_color(global.c_dim);
        draw_text_ext(16, 130, "ยังไม่เปิดใช้ ร้านสกินด้วย USDT รอที่อยู่ USDT ทางการที่ผู้จัดประกาศวันงาน", 24, 328);
    }
    if (yom_btn(16, 596, 344, 652, "← กลับ", "", true)) screen = "menu";
}
draw_set_halign(fa_left);
