if (instance_exists(obj_yom_play)) exit;   // ตอนเล่น จอเล่นวาดเอง
yom_use_font();

// ฉากมหาวิหาร + เงาพญายมจางๆ หลังชื่อเกม
yom_art_begin();
yom_scene_cathedral(tm, make_color_rgb(150, 70, 70));
yom_draw_enemy(272, 18 + round(sin(tm * 1.6) * 2), 4, global.pa_enemy, global.pa_boss_eye, false, yom_fmod(tm, 4.1) < 0.12, 0.55);
yom_parts_draw();
yom_art_end(0, 0);
yom_vignette();

// แถบบน: สถานะล็อกอิน (เกมไม่ล็อกอินเอง ขอเว็บเปิดหน้าล็อกอิน)
var addr = variable_global_exists("yom_addr") ? global.yom_addr : "";
if (global.yom_is_web) {
    if (addr == "") {
        if (yom_btn(24, 20, 200, 68, "Log in", "", true)) yom_send(json_stringify({ type: "login" }));
    } else yom_txt(24, 44, yom_short_addr(addr), global.c_dim, 1, fa_left);
} else yom_txt(24, 44, (os_browser == browser_not_a_browser) ? "Test mode (no web page)" : "PLAYTEST BUILD - no login, no NFT, random seed", global.c_dim, 1, fa_left);
yom_txt(1256, 44, "KUB Chain", global.c_dim, 1, fa_right);

if (screen == "menu") {
    yom_glow(640, 170, 300, global.pa_accent, 0.10 + 0.03 * sin(tm * 2));
    yom_txt(640, 160, "LOSS AND WOE", global.pa_trim, 6, fa_center);
    yom_txt(640, 222, "THE EIGHT HELLS", global.pa_accent, 2, fa_center);

    yom_notch(430, 270, 420, 420, 12, global.pa_panel, 0.92, global.pa_trim);
    var names = ["easy", "normal", "hard"], labels = ["Easy", "Normal", "Hard"];
    for (var i = 0; i < 3; i++) {
        var x1 = 450 + i * 130;
        if (yom_seg(x1, 290, x1 + 120, 340, labels[i], global.yom_diff == names[i])) { global.yom_diff = names[i]; yom_save_prefs(); }
    }
    if (yom_btn(450, 356, 830, 420, "Start", "Story: 8 hells x 10 stages", true)) start_run(global.yom_diff);
    yom_btn(450, 430, 830, 494, "Continue", "Not available yet", false);            // ระบบเซฟ รอกติกา
    if (yom_btn(450, 504, 830, 568, "Endless", "Samsara", true)) start_run("infinite");
    if (yom_btn(450, 590, 570, 670, "Skins", "", true))    screen = "skin";
    if (yom_btn(580, 590, 700, 670, "Settings", "", true)) screen = "settings";
    if (yom_btn(710, 590, 830, 670, "Stats", "", true))   screen = "stats";
    yom_txt(640, 704, (os_browser == browser_not_a_browser) ? "F11: full screen" : "", global.c_dim, 1, fa_center);
}
else if (screen == "waiting") {
    yom_notch(430, 270, 420, 300, 12, global.pa_panel, 0.92, global.pa_trim);
    yom_txt(640, 330, "Requesting a run...", global.c_hi, 2, fa_center);
    yom_txt(640, 372, (addr != "") ? "Please wait" : "Log in first (button at the top)", global.c_dim, 1, fa_center);
    if (yom_btn(450, 480, 830, 540, "Cancel", "", true)) screen = "menu";
}
else {
    // หน้าย่อย: ตั้งค่า / สถิติ / สกิน
    yom_notch(380, 120, 520, 520, 12, global.pa_panel, 0.94, global.pa_trim);
    if (screen == "settings") {
        yom_txt(640, 160, "SETTINGS", global.pa_trim, 3, fa_center);
        if (yom_btn(420, 220, 860, 280, "Sound: " + (global.yom_sound ? "On" : "Off"), "", true)) {
            global.yom_sound = global.yom_sound ? 0 : 1; audio_master_gain(global.yom_sound); yom_save_prefs();
        }
        if (os_browser == browser_not_a_browser && yom_btn(420, 296, 860, 356, "Full screen: " + (global.yom_full ? "On" : "Off"), "F11", true)) {
            global.yom_full = global.yom_full ? 0 : 1; yom_apply_fullscreen(); yom_save_prefs();
        }
    } else if (screen == "stats") {
        yom_txt(640, 160, "STATS", global.pa_trim, 3, fa_center);
        yom_txt(440, 240, "Runs played", global.c_dim, 2, fa_left); yom_txt(840, 240, string(global.yom_runs), global.c_hi, 2, fa_right);
        yom_txt(440, 290, "Wins", global.c_dim, 2, fa_left);        yom_txt(840, 290, string(global.yom_wins), global.c_hi, 2, fa_right);
        yom_txt(440, 340, "Best score", global.c_dim, 2, fa_left);  yom_txt(840, 340, string(global.yom_best), global.c_hi, 2, fa_right);
        draw_set_colour(global.c_dim); draw_text_ext(420, 400, "Stats are stored on this device only and are lost if browser data is cleared.", 18, 440);
    } else if (screen == "skin") {
        yom_txt(640, 160, "STICK SKINS", global.pa_trim, 3, fa_center);
        draw_set_colour(global.c_dim); draw_text_ext(420, 230, "Coming soon. The USDT skin shop opens once the official USDT address is announced on event day.", 18, 440);
    }
    if (yom_btn(420, 560, 860, 620, "< Back", "", true)) screen = "menu";
}
draw_set_halign(fa_left);
