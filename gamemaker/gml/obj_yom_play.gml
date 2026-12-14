// obj_yom_play — จอเล่น (ห้อง 360 × 720) แยกเป็น event ตามหัวข้อ
// ต้องมี font ชื่อ fnt_th ที่รองรับภาษาไทย (ดู SETUP.md ข้อ "ฟอนต์")
// ***ตัวเลข ตารางมือ เป้าแต้ม และจำนวนครั้ง เป็นค่าชั่วคราวทั้งหมด รอทีมยืนยันกติกา***

// ===== Create event =====
if (!variable_global_exists("yom_ready")) { global.yom_ready = false; global.yom_is_web = false; }
if (!variable_global_exists("yom_seed0"))  { global.yom_seed0 = 4821; }

hell_names = ["สัญชีวะ","กาฬสุตตะ","สังฆาตะ","โรรุวะ","มหาโรรุวะ","ตาปนะ","มหาตาปนะ","อเวจี"];
targets    = [300, 500, 1000, 1500, 2200, 3000, 4000, 5500]; // ชั่วคราว
hands_per_stage  = 4;   // ชั่วคราว
shakes_per_hand  = 3;   // ชั่วคราว
enemy_name   = "ผู้คุมนรก (จำลอง)";
enemy_effect = "ยังไม่มีผลพิเศษ";   // ทีมกำหนดเอฟเฟกต์ศัตรูทีหลัง

state = "wait";   // wait → play → over
sticks = [1,1,1,1,1];
held   = [false,false,false,false,false];
stage = 1; stage_score = 0; run_score = 0;
hands_left = 0; shakes_left = 0;
last = undefined;      // ผลมือที่ตีล่าสุด
actions = [];          // บันทึกการเล่นส่งให้ backend (รูปแบบชั่วคราว: เขย่าใหม่ = มาสก์ 0–31, ตีมือ = 32)
result_text = "";

// สีจาก mockup (ซีดหม่น คอนทราสต์ต่ำ)
c_bg    = make_color_rgb(23,26,31);
c_panel = make_color_rgb(36,40,48);
c_line  = make_color_rgb(56,61,72);
c_dim   = make_color_rgb(122,127,140);
c_hi    = make_color_rgb(189,183,166);
c_ember = make_color_rgb(165,108,95);
c_ochre = make_color_rgb(165,143,98);
c_wood  = make_color_rgb(165,143,98);
c_ink   = make_color_rgb(14,16,20);

// กฎลำดับการสุ่ม (JS ต้องทำเหมือนกัน): เริ่มมือ = สุ่ม 5 ก้านเรียง 0..4,
// เขย่าใหม่ = สุ่มเฉพาะก้านที่ไม่ค้างไว้ เรียงจากก้าน 0 ไป 4
roll_all = function() {
    for (var i = 0; i < 5; i++) sticks[i] = yom_stick();
    for (var i = 0; i < 5; i++) held[i] = false;
    shakes_left = shakes_per_hand;
    last = undefined;
};

reroll = function() {
    if (shakes_left <= 0) return;
    var mask = 0, any = false;
    for (var i = 0; i < 5; i++) { if (held[i]) mask |= (1 << i); else any = true; }
    if (!any) return;                       // ค้างครบทุกก้าน ไม่มีอะไรให้เขย่า
    array_push(actions, mask);
    for (var i = 0; i < 5; i++) if (!held[i]) sticks[i] = yom_stick();
    shakes_left--;
};

end_run = function(_win) {
    state = "over";
    result_text = _win ? "ผ่านครบ 8 ขุม" : "แพ้ที่ขุม " + string(stage);
    yom_report_end(_win, stage, run_score, actions);
    yom_record_run(_win, run_score);
};

play_hand = function() {
    var r = yom_score_hand(sticks);
    last = r;
    array_push(actions, 32);
    stage_score += r.total;
    run_score   += r.total;
    hands_left--;
    if (stage_score >= targets[stage - 1]) {
        yom_report_stage(stage, stage_score);
        if (stage >= 8) { end_run(true); return; }
        stage++; stage_score = 0; hands_left = hands_per_stage;
        roll_all();
    } else if (hands_left <= 0) {
        end_run(false);
    } else {
        var keep = last; roll_all(); last = keep;
    }
};

// ===== Step event =====
if (state == "wait") {
    // บนเว็บรอ init จากหน้าเว็บ ในโหมดทดสอบใน GameMaker เริ่มเองด้วย seed 4821
    if (global.yom_ready || !global.yom_is_web) {
        if (!global.yom_is_web) { yom_rng_seed(4821); global.yom_seed0 = 4821; global.run_id = "dev"; }
        hands_left = hands_per_stage;
        roll_all();
        state = "play";
    }
}
else if (state == "play" && mouse_check_button_pressed(mb_left)) {
    // แตะก้านเพื่อค้างไว้/ปล่อย
    for (var i = 0; i < 5; i++) {
        var sx = 20 + i * 64;
        if (point_in_rectangle(mouse_x, mouse_y, sx, 322, sx + 44, 470)) held[i] = !held[i];
    }
    if (point_in_rectangle(mouse_x, mouse_y, 16, 596, 174, 652)) play_hand();           // ตีมือ
    else if (point_in_rectangle(mouse_x, mouse_y, 186, 596, 344, 652)) reroll();        // เขย่าใหม่
}

// ===== Draw event =====
draw_set_font(fnt_th);
draw_set_color(c_bg); draw_rectangle(0, 0, 360, 720, false);

if (state == "wait") {
    draw_set_halign(fa_center); draw_set_color(c_dim);
    draw_text(180, 340, "รอเริ่มรอบ…");
    draw_set_halign(fa_left); exit;
}

// หัว: ขุม + ชื่อ
draw_set_halign(fa_left); draw_set_color(c_hi);
draw_text(16, 14, "ขุมที่ " + string(stage) + " / 8");
draw_set_halign(fa_right); draw_set_color(c_dim);
draw_text(344, 14, hell_names[stage - 1]);

// ศัตรู (ที่ว่างสำหรับ sprite จริง: draw_sprite(spr_enemy_xx, 0, 180, 40))
draw_set_color(c_panel); draw_rectangle(132, 40, 228, 144, false);
draw_set_color(c_line);  draw_rectangle(132, 40, 228, 144, true);
draw_set_halign(fa_center); draw_set_color(c_dim);
draw_text(180, 84, "ภาพศัตรู\n(ที่ว่าง)");

draw_set_color(c_hi);  draw_text(180, 150, enemy_name);
draw_set_color(c_dim); draw_text(180, 172, "ผล: " + enemy_effect);

// แถบเป้าแต้ม
var tgt = targets[stage - 1];
var frac = clamp(stage_score / tgt, 0, 1);
draw_set_color(c_line);  draw_rectangle(16, 204, 344, 218, false);
draw_set_color(c_ember); draw_rectangle(16, 204, 16 + 328 * frac, 218, false);
draw_set_halign(fa_left);  draw_set_color(c_dim); draw_text(16, 222, string(stage_score));
draw_set_halign(fa_right);                        draw_text(344, 222, "เป้า " + string(tgt));

// กล่อง แต้ม × ตัวคูณ = รวม
var pt = "-", mu = "-", tt = "-", nm = "";
if (last != undefined) { pt = string(last.point); mu = "x" + string(last.mult); tt = string(last.total); nm = last.name; }
else {
    var pv = yom_score_hand(sticks);   // ตัวอย่างสดของมือปัจจุบัน
    pt = string(pv.point); mu = "x" + string(pv.mult); tt = string(pv.total); nm = pv.name + " (ตัวอย่าง)";
}
var bx = [16, 112, 208], bw = [88, 88, 136], lb = ["แต้ม","ตัวคูณ","รวม"], vl = [pt, mu, tt];
for (var i = 0; i < 3; i++) {
    draw_set_color(c_panel); draw_rectangle(bx[i], 250, bx[i] + bw[i], 306, false);
    draw_set_color(c_line);  draw_rectangle(bx[i], 250, bx[i] + bw[i], 306, true);
    draw_set_halign(fa_center);
    draw_set_color(c_dim); draw_text(bx[i] + bw[i] / 2, 254, lb[i]);
    draw_set_color(c_hi);  draw_text(bx[i] + bw[i] / 2, 276, vl[i]);
}
draw_set_halign(fa_center); draw_set_color(c_dim);
draw_text(180, 308, nm);

// ไม้เซียมซี 5 ก้าน (ที่ว่างสำหรับ sprite: draw_sprite(spr_stick, sticks[i]-1, sx, sy))
for (var i = 0; i < 5; i++) {
    var sx = 20 + i * 64, sy = held[i] ? 330 : 346;
    draw_set_color(c_wood); draw_rectangle(sx, sy, sx + 44, 470, false);
    draw_set_color(c_ember); draw_rectangle(sx, sy, sx + 44, sy + 34, false);
    draw_set_color(c_ink);   draw_rectangle(sx, sy, sx + 44, 470, true);
    draw_set_halign(fa_center); draw_set_color(c_hi);
    draw_text(sx + 22, sy + 6, string(sticks[i]));
}
// กระบอก
draw_set_color(make_color_rgb(88,57,47)); draw_rectangle(10, 440, 350, 496, false);
draw_set_color(c_ink); draw_rectangle(10, 440, 350, 496, true);
// ก้านที่ค้างไว้ต้องชัด: วาดคำว่า "ค้างไว้" ทับกระบอก
for (var i = 0; i < 5; i++) if (held[i]) {
    draw_set_halign(fa_center); draw_set_color(c_ochre); draw_text(20 + i * 64 + 22, 456, "ค้างไว้");
}

// ช่องเครื่องราง 5 ช่อง (ว่าง)
for (var i = 0; i < 5; i++) {
    var rx = 16 + i * 68;
    draw_set_color(c_panel); draw_rectangle(rx, 520, rx + 56, 576, false);
    draw_set_color(c_line);  draw_rectangle(rx, 520, rx + 56, 576, true);
    draw_set_halign(fa_center); draw_set_color(c_dim); draw_text(rx + 28, 540, "—");
}

// ปุ่ม
var bl = [16, 186], bn = ["ตีมือ","เขย่าใหม่"], bs = ["เหลือ " + string(hands_left), "เหลือ " + string(shakes_left)];
for (var i = 0; i < 2; i++) {
    var dis = (i == 1 && shakes_left <= 0) || state == "over";
    draw_set_color(c_panel); draw_rectangle(bl[i], 596, bl[i] + 158, 652, false);
    draw_set_color(dis ? c_line : c_dim); draw_rectangle(bl[i], 596, bl[i] + 158, 652, true);
    draw_set_halign(fa_center); draw_set_color(dis ? c_line : c_hi);
    draw_text(bl[i] + 79, 604, bn[i]);
    draw_set_color(c_dim); draw_text(bl[i] + 79, 626, bs[i]);
}

if (state == "over") {
    draw_set_alpha(0.75); draw_set_color(c_ink); draw_rectangle(0, 0, 360, 720, false); draw_set_alpha(1);
    draw_set_halign(fa_center); draw_set_color(c_hi);
    draw_text(180, 320, result_text);
    draw_set_color(c_dim); draw_text(180, 350, "คะแนนรวม " + string(run_score));
    if (yom_btn(60, 420, 300, 476, "กลับเมนู", "", true)) {
        global.yom_ready = false;   // รอบถัดไปต้องขอ runId ใหม่จากเว็บ
        instance_destroy();
    }
}
draw_set_halign(fa_left);
