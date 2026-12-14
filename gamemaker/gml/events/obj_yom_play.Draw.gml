draw_set_font(fnt_main);
draw_set_color(global.c_bg); draw_rectangle(0, 0, 360, 720, false);

if (state == "wait") {
    draw_set_halign(fa_center); draw_set_color(global.c_dim);
    draw_text(180, 340, "Waiting for run...");
    draw_set_halign(fa_left); exit;
}

var hell = global.yom_rules.hells[hell_i];
// หัว: ขุม + ชื่อ
draw_set_halign(fa_left); draw_set_color(global.c_hi);
draw_text(16, 14, "Hell " + string(hell_i + 1) + " / 8  -  Stage " + string(stage_i + 1) + " / 10");
draw_set_halign(fa_right); draw_set_color(global.c_dim);
draw_text(344, 14, hell.name);

// ศัตรู (ที่ว่างสำหรับ sprite จริง: draw_sprite(spr_enemy_xx, 0, 180, 40))
// palette swap: ภาพศัตรูชุดเดียว เปลี่ยนสีตามขุม (ตอนนี้ใช้สีพื้นแทนภาพ)
var tn = hell.tint;
draw_set_color(make_color_rgb(tn[0] * 0.45, tn[1] * 0.45, tn[2] * 0.45)); draw_rectangle(132, 40, 228, 144, false);
draw_set_color(is_boss ? global.c_ember : global.c_line);  draw_rectangle(132, 40, 228, 144, true);
draw_set_halign(fa_center); draw_set_color(global.c_dim);
draw_text(180, 84, "Enemy art\n(placeholder)");
if (is_boss) { draw_set_color(global.c_ember); draw_text(180, 46, "BOSS"); draw_set_color(global.c_dim); }
draw_set_color(global.c_hi);  draw_text(180, 150, enemy_name);
draw_set_color(global.c_dim); draw_text_ext(180, 172, "Effect: " + enemy_effect, 18, 328);

// แถบเป้าแต้ม
var frac = clamp(stage_score / target, 0, 1);
draw_set_color(global.c_line);  draw_rectangle(16, 214, 344, 226, false);
draw_set_color(global.c_ember); draw_rectangle(16, 214, 16 + 328 * frac, 226, false);
draw_set_halign(fa_left);  draw_set_color(global.c_dim); draw_text(16, 228, string(stage_score));
draw_set_halign(fa_right);                        draw_text(344, 228, "Target " + string(target));

// กล่อง แต้ม × ตัวคูณ = รวม
var pv = (last != undefined) ? last : yom_score_hand(sticks, enemy_fx, relics, hands_left == 1);
var nm = pv.name + ((last != undefined) ? "" : " (preview)");
var pt = string(pv.point), mu = "x" + string(pv.mult), tt = string(pv.total);
var bx = [16, 112, 208], bw = [88, 88, 136], lb = ["Points","Mult","Total"], vl = [pt, mu, tt];
for (var i = 0; i < 3; i++) {
    draw_set_color(global.c_panel); draw_rectangle(bx[i], 256, bx[i] + bw[i], 308, false);
    draw_set_color(global.c_line);  draw_rectangle(bx[i], 256, bx[i] + bw[i], 308, true);
    draw_set_halign(fa_center);
    draw_set_color(global.c_dim); draw_text(bx[i] + bw[i] / 2, 258, lb[i]);
    draw_set_color(global.c_hi);  draw_text(bx[i] + bw[i] / 2, 280, vl[i]);
}
draw_set_halign(fa_center); draw_set_color(global.c_dim);
draw_text(180, 310, nm);

// ไม้เซียมซี 5 ก้าน (ที่ว่างสำหรับ sprite: draw_sprite(spr_stick, sticks[i]-1, sx, sy))
for (var i = 0; i < 5; i++) {
    var sx = 20 + i * 64, sy = held[i] ? 330 : 346;
    draw_set_color(global.c_ochre); draw_rectangle(sx, sy, sx + 44, 470, false);
    draw_set_color(global.c_ember); draw_rectangle(sx, sy, sx + 44, sy + 34, false);
    draw_set_color(global.c_ink);   draw_rectangle(sx, sy, sx + 44, 470, true);
    draw_set_halign(fa_center); draw_set_color(global.c_hi);
    draw_text(sx + 22, sy + 6, string(sticks[i]));
}
// กระบอก
draw_set_color(make_color_rgb(88,57,47)); draw_rectangle(10, 440, 350, 496, false);
draw_set_color(global.c_ink); draw_rectangle(10, 440, 350, 496, true);
for (var i = 0; i < 5; i++) if (held[i]) {
    draw_set_halign(fa_center); draw_set_color(global.c_ochre); draw_text(20 + i * 64 + 22, 456, "HELD");
}
draw_set_halign(fa_center); draw_set_color(global.c_dim);
draw_text(180, 500, "Hold " + string(held_count()) + " / " + string(max_hold) + " sticks");

// ช่องเครื่องราง 5 ช่อง (แสดงชื่อย่อ)
for (var i = 0; i < 5; i++) {
    var rx = 16 + i * 68, has = i < array_length(relics);
    draw_set_color(global.c_panel); draw_rectangle(rx, 524, rx + 56, 580, false);
    draw_set_color(has ? global.c_ochre : global.c_line);  draw_rectangle(rx, 524, rx + 56, 580, true);
    draw_set_halign(fa_center); draw_set_color(has ? global.c_hi : global.c_dim);
    draw_text(rx + 28, 544, has ? string_copy(yom_relic(relics[i]).name, 1, 6) : "-");
}
if (array_length(relics) > 5) { draw_set_halign(fa_right); draw_set_color(global.c_dim); draw_text(344, 582, "+" + string(array_length(relics) - 5)); }
if (note_t > 0) { draw_set_halign(fa_center); draw_set_color(global.c_ochre); draw_text(180, 560, note); }

// ปุ่ม
var bl = [16, 186], bn = ["Play Hand","Shake"], bs = [string(hands_left) + " left", string(shakes_left) + " left"];
for (var i = 0; i < 2; i++) {
    var dis = (i == 1 && shakes_left <= 0) || state == "over";
    draw_set_color(global.c_panel); draw_rectangle(bl[i], 596, bl[i] + 158, 652, false);
    draw_set_color(dis ? global.c_line : global.c_dim); draw_rectangle(bl[i], 596, bl[i] + 158, 652, true);
    draw_set_halign(fa_center); draw_set_color(dis ? global.c_line : global.c_hi);
    draw_text(bl[i] + 79, 604, bn[i]);
    draw_set_color(global.c_dim); draw_text(bl[i] + 79, 626, bs[i]);
}

if (state == "over") {
    draw_set_alpha(0.75); draw_set_color(global.c_ink); draw_rectangle(0, 0, 360, 720, false); draw_set_alpha(1);
    draw_set_halign(fa_center); draw_set_color(global.c_hi);
    draw_text(180, 320, result_text);
    draw_set_color(global.c_dim); draw_text(180, 350, "Total score " + string(run_score));
    if (yom_btn(60, 420, 300, 476, "Back to Menu", "", true)) {
        global.yom_ready = false;   // รอบถัดไปต้องขอ runId ใหม่จากเว็บ
        instance_destroy();
    }
}
draw_set_halign(fa_left);
