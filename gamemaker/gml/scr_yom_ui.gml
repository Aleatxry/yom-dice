// scr_yom_ui — ตัวช่วยวาด UI (Script asset) ใช้กับห้อง 360 × 720
// Needs a font asset named fnt_main (see SETUP.md)

function yom_colors_init() {
    global.c_bg    = make_color_rgb(23,26,31);
    global.c_panel = make_color_rgb(36,40,48);
    global.c_hover = make_color_rgb(45,50,60);
    global.c_line  = make_color_rgb(56,61,72);
    global.c_dim   = make_color_rgb(122,127,140);
    global.c_hi    = make_color_rgb(189,183,166);
    global.c_ember = make_color_rgb(165,108,95);
    global.c_ochre = make_color_rgb(165,143,98);
    global.c_ink   = make_color_rgb(14,16,20);
}

// ปุ่ม: คืน true เฉพาะเฟรมที่ปล่อยเมาส์/นิ้วบนปุ่มที่ใช้งานได้ ต้องเรียกใน Draw event
// ปุ่มสูงอย่างน้อย 48 px เพื่อแตะง่ายบนมือถือ
function yom_btn(_x1, _y1, _x2, _y2, _label, _sub, _enabled) {
    var hover = _enabled && point_in_rectangle(mouse_x, mouse_y, _x1, _y1, _x2, _y2);
    draw_set_color(hover ? global.c_hover : global.c_panel); draw_rectangle(_x1, _y1, _x2, _y2, false);
    draw_set_color(_enabled ? global.c_dim : global.c_line); draw_rectangle(_x1, _y1, _x2, _y2, true);
    draw_set_halign(fa_center); draw_set_valign(fa_middle);
    var cx = (_x1 + _x2) / 2, cy = (_y1 + _y2) / 2;
    draw_set_color(_enabled ? global.c_hi : global.c_line);
    if (_sub == "") draw_text(cx, cy, _label);
    else {
        draw_text(cx, cy - 9, _label);
        draw_set_color(global.c_dim); draw_text(cx, cy + 12, _sub);
    }
    draw_set_valign(fa_top);
    return hover && mouse_check_button_released(mb_left);
}

// ปุ่มเลือก (ใช้กับความยาก): _on = true คือถูกเลือกอยู่ ใช้ขอบสีทอง + ไม่พึ่งสีอย่างเดียว (มีจุด ● นำหน้า)
function yom_seg(_x1, _y1, _x2, _y2, _label, _on) {
    var hover = point_in_rectangle(mouse_x, mouse_y, _x1, _y1, _x2, _y2);
    draw_set_color(_on ? global.c_hover : global.c_panel); draw_rectangle(_x1, _y1, _x2, _y2, false);
    draw_set_color(_on ? global.c_ochre : global.c_line); draw_rectangle(_x1, _y1, _x2, _y2, true);
    draw_set_halign(fa_center); draw_set_valign(fa_middle);
    draw_set_color(_on ? global.c_hi : global.c_dim);
    draw_text((_x1 + _x2) / 2, (_y1 + _y2) / 2, (_on ? "> " : "") + _label);
    draw_set_valign(fa_top);
    return hover && mouse_check_button_released(mb_left);
}

// ---- เก็บค่าในเครื่อง (ini) ใน HTML5 GameMaker เก็บลง local storage ของเบราว์เซอร์
// ***ผมยังไม่ได้ทดสอบกับ export จริง*** ถ้าค่าไม่คงอยู่หลังรีเฟรช ให้แจ้งผม
function yom_load_prefs() {
    ini_open("yom.ini");
    global.yom_sound = ini_read_real("s", "sound", 1);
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

// ใช้ฟอนต์ fnt_main ถ้ามี (SETUP.md ข้อ 11) ไม่มีก็ใช้ฟอนต์เริ่มต้นของ GameMaker
function yom_use_font() {
    var f = asset_get_index("fnt_main");
    if (f != -1) draw_set_font(f);
}
