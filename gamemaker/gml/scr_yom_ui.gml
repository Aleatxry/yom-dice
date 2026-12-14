// scr_yom_ui — ตัวช่วยวาด UI (Script asset) ห้อง 1280 x 720 แนวนอน ธีม Cathedral Crimson
// Needs a font asset named fnt_main (see SETUP.md); ไม่มีก็ใช้ฟอนต์เริ่มต้นแล้วขยาย 2 เท่า (ได้ตัวหนังสือแบบพิกเซล)

function yom_colors_init() {
    yom_art_init();
    global.c_bg    = global.pa_bg0;
    global.c_panel = global.pa_panel;
    global.c_hover = yom_shade(global.pa_panel, 0.10);
    global.c_line  = global.pa_line;
    global.c_dim   = global.pa_dim;
    global.c_hi    = global.pa_text;
    global.c_ember = global.pa_accent;
    global.c_ochre = global.pa_trim;
    global.c_ink   = make_color_rgb(14, 8, 10);
}

// ตัวหนังสือมีเงา _sc = ขนาด (1, 2, 3 ...) จัดกึ่งกลางแนวตั้งที่ _y
function yom_txt(_x, _y, _s, _col, _sc, _ha) {
    draw_set_halign(_ha); draw_set_valign(fa_middle);
    draw_set_colour(c_black); draw_text_transformed(_x + _sc, _y + _sc, _s, _sc, _sc, 0);
    draw_set_colour(_col);    draw_text_transformed(_x, _y, _s, _sc, _sc, 0);
    draw_set_valign(fa_top); draw_set_halign(fa_left);
}

// กรอบมุมบาก (แบบพิกเซล) _fa = ความทึบพื้น, _line = สีขอบ (-1 = ไม่มีขอบ) ขอบหนา 2 px
function yom_notch(_x, _y, _w, _h, _n, _fill, _fa, _line) {
    draw_set_alpha(_fa); draw_set_colour(_fill);
    draw_rectangle(_x + _n, _y, _x + _w - _n, _y + _h, false);
    draw_rectangle(_x, _y + _n, _x + _w, _y + _h - _n, false);
    draw_set_alpha(1);
    if (_line == -1) return;
    var x2 = _x + _w, y2 = _y + _h;
    draw_set_colour(_line);
    draw_rectangle(_x + _n, _y, x2 - _n, _y + 1, false);
    draw_rectangle(_x + _n, y2 - 1, x2 - _n, y2, false);
    draw_rectangle(_x, _y + _n, _x + 1, y2 - _n, false);
    draw_rectangle(x2 - 1, _y + _n, x2, y2 - _n, false);
    draw_rectangle(_x + _n, _y, _x + _n + 1, _y + _n, false);   draw_rectangle(_x, _y + _n, _x + _n, _y + _n + 1, false);
    draw_rectangle(x2 - _n - 1, _y, x2 - _n, _y + _n, false);   draw_rectangle(x2 - _n, _y + _n, x2, _y + _n + 1, false);
    draw_rectangle(_x + _n, y2 - _n, _x + _n + 1, y2, false);   draw_rectangle(_x, y2 - _n - 1, _x + _n, y2 - _n, false);
    draw_rectangle(x2 - _n - 1, y2 - _n, x2 - _n, y2, false);   draw_rectangle(x2 - _n, y2 - _n - 1, x2, y2 - _n, false);
}

// ปุ่ม: คืน true เฉพาะเฟรมที่ปล่อยเมาส์บนปุ่มที่ใช้งานได้ ต้องเรียกใน Draw event ปุ่มสูงอย่างน้อย 48 px
function yom_btn(_x1, _y1, _x2, _y2, _label, _sub, _enabled) {
    var hover = _enabled && point_in_rectangle(mouse_x, mouse_y, _x1, _y1, _x2, _y2);
    var press = hover && mouse_check_button(mb_left);
    var dy = press ? 2 : 0;
    if (hover) yom_glow((_x1 + _x2) / 2, (_y1 + _y2) / 2, (_x2 - _x1) * 0.6, global.pa_accent, 0.18);
    yom_notch(_x1, _y1 + dy, _x2 - _x1, _y2 - _y1, 8, hover ? global.c_hover : global.c_panel, 0.94,
        _enabled ? (hover ? global.pa_accent : global.pa_trim) : global.c_line);
    if (_enabled) { draw_set_colour(global.pa_trim); draw_rectangle((_x1 + _x2) / 2 - 8, _y1 - 1 + dy, (_x1 + _x2) / 2 + 8, _y1 + 2 + dy, false); }
    var cx = (_x1 + _x2) / 2, cy = (_y1 + _y2) / 2 + dy;
    var col = _enabled ? global.c_hi : global.c_line;
    var room_w = (_x2 - _x1) - 20;   // ตัวหนังสือยาวเกินปุ่ม ย่อให้พอดี
    var lsc = min(2, room_w / max(1, string_width(_label)));
    if (_sub == "") yom_txt(cx, cy, _label, col, lsc, fa_center);
    else {
        yom_txt(cx, cy - 10, _label, col, lsc, fa_center);
        yom_txt(cx, cy + 16, _sub, _enabled ? global.c_dim : global.c_line, min(1, room_w / max(1, string_width(_sub))), fa_center);
    }
    return hover && mouse_check_button_released(mb_left);
}

// ปุ่มเลือก (ความยาก): _on = ถูกเลือก ใช้ขอบทอง + เครื่องหมาย > นำหน้า (ไม่พึ่งสีอย่างเดียว)
function yom_seg(_x1, _y1, _x2, _y2, _label, _on) {
    var hover = point_in_rectangle(mouse_x, mouse_y, _x1, _y1, _x2, _y2);
    yom_notch(_x1, _y1, _x2 - _x1, _y2 - _y1, 6, _on ? global.c_hover : global.c_panel, 0.94, _on ? global.pa_trim : (hover ? global.c_dim : global.c_line));
    var lb = (_on ? "> " : "") + _label;
    yom_txt((_x1 + _x2) / 2, (_y1 + _y2) / 2, lb, _on ? global.c_hi : global.c_dim, min(2, ((_x2 - _x1) - 16) / max(1, string_width(lb))), fa_center);
    return hover && mouse_check_button_released(mb_left);
}

// ---- เก็บค่าในเครื่อง (ini) ใน HTML5 GameMaker เก็บลง local storage ของเบราว์เซอร์
// ***ยังไม่ได้ทดสอบกับ export จริง*** ถ้าค่าไม่คงอยู่หลังรีเฟรช ให้แจ้ง
function yom_load_prefs() {
    ini_open("yom.ini");
    global.yom_sound = ini_read_real("s", "sound", 1);
    global.yom_full  = ini_read_real("s", "full", 1);
    global.yom_diff  = ini_read_string("s", "diff", "normal");
    global.yom_runs  = ini_read_real("st", "runs", 0);
    global.yom_wins  = ini_read_real("st", "wins", 0);
    global.yom_best  = ini_read_real("st", "best", 0);
    ini_close();
    audio_master_gain(global.yom_sound);
}
function yom_save_prefs() {
    ini_open("yom.ini");
    ini_write_real("s", "sound", global.yom_sound);
    ini_write_real("s", "full", global.yom_full);
    ini_write_string("s", "diff", global.yom_diff);
    ini_write_real("st", "runs", global.yom_runs);
    ini_write_real("st", "wins", global.yom_wins);
    ini_write_real("st", "best", global.yom_best);
    ini_close();
}
function yom_record_run(_win, _score) {
    global.yom_runs++;
    if (_win) global.yom_wins++;
    if (_score > global.yom_best) global.yom_best = _score;
    yom_save_prefs();
}
function yom_short_addr(_a) {
    if (string_length(_a) < 12) return _a;
    return string_copy(_a, 1, 6) + "..." + string_copy(_a, string_length(_a) - 3, 4);
}

// เต็มจอ: ใช้กับเกมบนเครื่อง (desktop) บนเว็บหน้าเว็บเป็นคนจัดขนาด
function yom_apply_fullscreen() {
    if (os_browser == browser_not_a_browser) window_set_fullscreen(global.yom_full == 1);
}

// ใช้ฟอนต์ fnt_main ถ้ามี (SETUP.md ข้อ 11) ไม่มีก็ใช้ฟอนต์เริ่มต้นของ GameMaker
function yom_use_font() {
    var f = asset_get_index("fnt_main");
    if (f != -1) draw_set_font(f);
}
