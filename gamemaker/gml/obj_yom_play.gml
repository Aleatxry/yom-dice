// obj_yom_play — จอเล่น แนวนอน 1280 x 720 (ธีม Cathedral Crimson) แยกเป็น event ตามหัวข้อ
// กติกา/ศัตรู/relic อ่านจาก global.yom_rules (สร้างจาก rules.json ***ค่าทั้งหมดเป็นร่างชั่วคราว***)
// ลำดับการเรียกตัวสุ่ม (yom_rng) ต้องตรงกับ src/game-logic/run.mjs ทุกครั้ง animation เป็นงานภาพอย่างเดียว:
// ระหว่าง animation ล็อกการกด จึงไม่มีการสุ่มแทรก และลำดับ roll/drop เหมือนเดิม

// ===== Create event =====
if (!variable_global_exists("yom_ready")) { global.yom_ready = false; global.yom_is_web = false; }
if (!variable_global_exists("yom_seed0"))  { global.yom_seed0 = 4821; }
yom_art_init();

state = "wait";   // wait -> play -> score -> (clear -> play) ... -> over
sticks = [1,1,1,1,1];
held   = [false,false,false,false,false];
tumble = [false,false,false,false,false];   // ก้านที่กำลังสั่น (ภาพ)
relics = [];                 // รหัส relic ที่ถืออยู่ในรอบนี้ พก NFT เข้ารอบยังไม่ได้ต่อ (ต้องมีหน้าเลือก)
hell_i = 0; stage_i = 0;     // ขุม 0..7, ด่านในขุม 0..9 (9 = บอส)
is_boss = false; stage_score = 0; run_score = 0;
hands_left = 0; shakes_left = 0; max_hold = 5; target = 1;
enemy_name = ""; enemy_effect = ""; enemy_fx = [];
last = undefined;            // ผลมือที่กำลังคิดแต้ม
actions = [];                // บันทึกการเล่น: เขย่าใหม่ = มาสก์ก้านที่ค้างไว้ (0–31) · ตีมือ = 32
result_text = ""; won = false;
note = ""; note_t = 0;
// ภาพเคลื่อนไหว (วินาที)
tm = 0; shake_t = 0; anim_t = 0; hit_done = false;
flash_t = 0; kb_t = 0; float_t = 0; float_txt = ""; scr_shake = 0; pop_t = 0;
enemy_in = 0; dying = 0; over_t = 0; bar_shown = 0; trail_shown = 0; burst_done = false;
relic_scroll = 0; relic_sel = -1;   // แผง relic: แถวบนสุดที่แสดง, ชิ้นที่เลือกดู
SHAKE_TIME = 0.55;

begin_stage = function() {
    var info = yom_stage_info(hell_i, stage_i);
    var p = yom_stage_params(hell_i, stage_i, relics);
    hands_left = p.hands; max_hold = p.max_hold;
    stage_score = 0; bar_shown = 0; trail_shown = 0; target = info.target; is_boss = info.boss;
    enemy_name = info.enemy.name; enemy_fx = info.enemy.effects; enemy_effect = yom_enemy_text(info.enemy.effects);
    enemy_in = 0; dying = 0; burst_done = false;
};

// ลำดับการสุ่ม (JS ต้องเหมือนกัน): เริ่มมือ = สุ่ม 5 ก้านเรียง 0..4, เขย่าใหม่ = สุ่มเฉพาะก้านที่ไม่ค้างไว้ เรียง 0..4
roll_all = function() {
    for (var i = 0; i < 5; i++) { sticks[i] = yom_stick(); held[i] = false; tumble[i] = true; }
    var p = yom_stage_params(hell_i, stage_i, relics);
    shakes_left = p.shakes;
    last = undefined; shake_t = SHAKE_TIME;
};

held_count = function() {
    var n = 0;
    for (var i = 0; i < 5; i++) if (held[i]) n++;
    return n;
};

reroll = function() {
    if (shakes_left <= 0) return;
    var mask = 0, any = false;
    for (var i = 0; i < 5; i++) { if (held[i]) mask |= (1 << i); else any = true; }
    if (!any) return;
    array_push(actions, mask);
    for (var i = 0; i < 5; i++) { tumble[i] = !held[i]; if (!held[i]) sticks[i] = yom_stick(); }
    shakes_left--; shake_t = SHAKE_TIME;
};

end_run = function(_win) {
    state = "over"; over_t = 0; won = _win;
    result_text = _win ? "ALL 8 HELLS CLEARED" : "FELL IN HELL " + string(hell_i + 1);
    yom_report_end(_win, hell_i + 1, run_score, actions);
    yom_record_run(_win, run_score);
};

// ตีมือ: คิดแต้มทันที แต่บวกแต้ม/ตัดสินผลหลัง animation (ไม่มีการสุ่มระหว่างนั้น)
play_hand = function() {
    last = yom_score_hand(sticks, enemy_fx, relics, hands_left == 1);
    array_push(actions, 32);
    state = "score"; anim_t = 0; hit_done = false; pop_t = 0.3;
};

// ===== Step event =====
var dt = min(delta_time / 1000000, 0.05);
tm += dt;
note_t = max(0, note_t - dt); shake_t = max(0, shake_t - dt); pop_t = max(0, pop_t - dt);
flash_t = max(0, flash_t - dt); kb_t = max(0, kb_t - dt); float_t = max(0, float_t - dt);
scr_shake = max(0, scr_shake - dt * 24);
enemy_in = min(1, enemy_in + dt * 1.8);
bar_shown = lerp(bar_shown, stage_score, min(1, dt * 7));
if (flash_t <= 0) trail_shown = lerp(trail_shown, bar_shown, min(1, dt * 2.5));   // ส่วนเลือดที่เพิ่งเสีย ค่อยๆ หายตาม

if (state == "wait") {
    // บนเว็บรอ init จากหน้าเว็บ ในโหมดทดสอบเริ่มเองด้วย seed สุ่ม
    if (global.yom_ready || !global.yom_is_web) {
        // โหมดทดสอบ (ไม่ผ่านเว็บ): สุ่ม seed ใหม่ทุกรอบ แสดงเลข seed บนจอ ใช้แจ้งบั๊กแล้วเล่นซ้ำได้ (โหมดนี้ไม่ส่งผลไป backend)
        if (!global.yom_is_web) { randomize(); global.yom_seed0 = irandom_range(1, 2147483646); yom_rng_seed(global.yom_seed0); global.run_id = "dev"; }
        begin_stage();
        roll_all();
        state = "play";
    }
}
else if (state == "play" && shake_t <= 0) {
    // แตะก้านเพื่อค้างไว้/ปล่อย (ศัตรูบางตัวจำกัดจำนวนก้านที่ค้างได้) คีย์ลัด: 1–5 ค้าง, Space ตีมือ, R เขย่า
    for (var i = 0; i < 5; i++) {
        var sx = 454 + i * 80;
        var hit_stick = mouse_check_button_pressed(mb_left) && point_in_rectangle(mouse_x, mouse_y, sx - 6, 462, sx + 58, 612);
        if (hit_stick || keyboard_check_pressed(ord(string(i + 1)))) {
            if (held[i]) held[i] = false;
            else if (held_count() < max_hold) held[i] = true;
        }
    }
    if ((mouse_check_button_pressed(mb_left) && point_in_rectangle(mouse_x, mouse_y, 428, 636, 632, 696)) || keyboard_check_pressed(vk_space)) play_hand();
    else if ((mouse_check_button_pressed(mb_left) && point_in_rectangle(mouse_x, mouse_y, 648, 636, 852, 696)) || keyboard_check_pressed(ord("R"))) reroll();
}
else if (state == "score") {
    anim_t += dt;
    if (!hit_done && anim_t >= 0.7) {
        hit_done = true;
        stage_score += last.total; run_score += last.total; hands_left--;
        flash_t = 0.12; kb_t = 0.25; scr_shake = 6; float_t = 1.1; float_txt = "-" + string(last.total);
        yom_parts_burst(320, 90, 14, global.pa_accent);
    }
    if (anim_t >= 1.3) {
        var last_stage = global.yom_rules.stages.perHell - 1;
        if (stage_score >= target) {
            if (stage_i == last_stage) yom_report_stage(hell_i + 1, run_score);   // รายงานเมื่อจบขุม
            if (hell_i == array_length(global.yom_rules.hells) - 1 && stage_i == last_stage) { end_run(true); }
            else {
                // ผ่านด่านที่ 5 หรือบอส: อาจได้ relic ธรรมดา (สุ่มจาก seed ของรอบ ตรวจย้อนหลังได้)
                if (yom_drop_after(hell_i, stage_i)) {
                    var drop = yom_roll_plain_drop(hell_i + 1);
                    if (drop != "" && array_length(relics) < global.yom_rules.maxRelics) {
                        array_push(relics, drop);
                        note = "RELIC FOUND: " + yom_relic(drop).name; note_t = 3.5;
                        relic_sel = array_length(relics) - 1; relic_scroll = max(0, relic_sel - 3);
                    }
                }
                state = "clear"; anim_t = 0;
            }
        }
        else if (hands_left <= 0) end_run(false);
        else { roll_all(); state = "play"; }
    }
}
else if (state == "clear") {
    anim_t += dt;
    dying = min(1, anim_t / 0.7);
    if (!burst_done) { burst_done = true; yom_parts_burst(320, 80, 50, global.pa_eye); }
    if (anim_t >= 1.4) {
        stage_i++;
        if (stage_i >= global.yom_rules.stages.perHell) { stage_i = 0; hell_i++; }
        begin_stage();
        roll_all();
        state = "play";
    }
}
else if (state == "over") over_t += dt;

// ===== Draw event =====
yom_use_font();
var hell = global.yom_rules.hells[hell_i];
var tint = make_color_rgb(hell.tint[0], hell.tint[1], hell.tint[2]);
var ox = 0, oy = 0;
if (scr_shake > 0) { ox = irandom_range(-scr_shake, scr_shake); oy = irandom_range(-scr_shake, scr_shake); }

// ---- ฉาก + ศัตรู (ครึ่งความละเอียด)
// ภาพศัตรูจริง (ถ้ามี) สร้าง sprite ก่อนเริ่มวาดลง surface ฉาก  บอสยังไม่มีภาพ ใช้เงาชั่วคราว
var espr = (state == "wait" || is_boss) ? -1 : yom_enemy_sprite(enemy_name, hell_i);
yom_art_begin();
yom_scene_cathedral(tm, tint);
if (state != "wait" && espr != -1) {
    var ea2 = yom_ease(enemy_in) * (1 - dying);
    var foot = 136 + round((1 - yom_ease(enemy_in)) * 24) + round(dying * 24);
    yom_glow(320, 90, 70, tint, 0.16 * ea2);   // แสงหลังตัว
    yom_draw_enemy_sprite(espr, enemy_name, 320 + (kb_t > 0 ? 4 : 0), foot, tm, flash_t > 0 || (dying > 0 && dying < 0.15), ea2);
}
else if (state != "wait") {
    var px = 4, ew = 24 * px, eh = 28 * px;
    var ea = yom_ease(enemy_in) * (1 - dying);
    var ex = 320 - ew / 2 + (kb_t > 0 ? 4 : 0);
    var ey = 134 - eh + round(sin(tm * 2.2) * 1.5) + round((1 - yom_ease(enemy_in)) * 24) + round(dying * 24);
    if (is_boss) yom_glow(320, 80, 80, global.pa_boss_eye, (0.22 + 0.06 * sin(tm * 3)) * ea);
    draw_set_alpha(0.45 * ea); draw_set_colour(c_black); draw_ellipse(274, 132, 366, 140, false); draw_set_alpha(1);
    var body = merge_colour(global.pa_enemy, tint, 0.25);
    var hitflash = flash_t > 0 || (dying > 0 && dying < 0.15);
    yom_draw_enemy(ex, ey, px, body, is_boss ? global.pa_boss_eye : global.pa_eye, hitflash, yom_fmod(tm, 3.3) < 0.12, ea);
}
yom_parts_draw();
yom_art_end(ox, oy);
yom_vignette();

if (state == "wait") { yom_txt(640, 360, "Waiting for run...", global.c_dim, 2, fa_center); exit; }

// ---- แถบเลือดศัตรู (บนสุด): เลือด = แต้มที่ยังต้องทำอีกในด่านนี้
var hp_left = max(0, target - round(bar_shown));
var hp_col = is_boss ? global.pa_boss_eye : global.pa_bar;
yom_notch(436, 12, 408, 48, 8, global.pa_panel, 0.85, is_boss ? global.pa_boss_eye : global.pa_trim);
yom_txt(452, 26, (is_boss ? "BOSS  " : "") + string_upper(enemy_name), is_boss ? global.pa_boss_eye : global.c_hi, 1, fa_left);
yom_txt(828, 26, "HP " + string(hp_left) + " / " + string(target), global.c_hi, 1, fa_right);
yom_hp_bar(452, 38, 828, 50, clamp(1 - bar_shown / target, 0, 1), clamp(1 - trail_shown / target, 0, 1), hp_col);

// ---- แผงกลาง
yom_notch(412, 284, 456, 424, 12, global.pa_panel, 0.95, global.pa_trim);
yom_notch(418, 290, 444, 412, 10, global.pa_panel, 0, global.pa_line);
draw_set_colour(global.pa_trim);
draw_triangle(424, 284, 436, 284, 430, 262, false); draw_triangle(844, 284, 856, 284, 850, 262, false);
draw_triangle(630, 284, 640, 274, 650, 284, false); draw_triangle(630, 284, 640, 294, 650, 284, false);

var cxs = [432, 572, 712], cws = [132, 132, 136];
var row1 = [string(hell_i + 1) + "/8", string(stage_i + 1) + "/10", string(target)];
var lb1 = ["HELL", is_boss ? "BOSS" : "STAGE", "TARGET"];
var lb2 = ["POINTS", "MULT", "TOTAL"];
var pop_total = (state == "score" && anim_t > 0.6 && anim_t < 0.8);
for (var i = 0; i < 3; i++) {
    var cc = cxs[i] + cws[i] / 2;
    yom_txt(cc, 300, lb1[i], (i == 1 && is_boss) ? global.pa_boss_eye : global.c_dim, 1, fa_center);
    yom_notch(cxs[i], 312, cws[i], 38, 6, global.c_ink, 0.7, global.c_line);
    yom_txt(cc, 331, row1[i], global.c_hi, 2, fa_center);
    yom_txt(cc, 386, lb2[i], global.c_dim, 1, fa_center);
    yom_notch(cxs[i], 396, cws[i], 48, 6, global.c_ink, 0.7, (i == 2 && pop_total) ? global.pa_accent : global.c_line);
    draw_set_colour(global.pa_trim); draw_rectangle(cc - 6, 394, cc + 6, 397, false);
}
// แถบเป้าแต้ม
var hp_f = clamp(1 - bar_shown / target, 0, 1), hp_tf = clamp(1 - trail_shown / target, 0, 1);
yom_hp_bar(432, 362, 848, 372, hp_f, hp_tf, is_boss ? global.pa_boss_eye : global.pa_bar);

// แต้ม × ตัวคูณ = รวม (นับขึ้นตอนตีมือ / ตัวอย่างจางๆ ตอนเลือก)
var v_pt = "-", v_mu = "-", v_tt = "-", hand_lbl = "", vcol = global.c_dim;
if (state == "score" && last != undefined) {
    vcol = global.c_hi;
    v_pt = string(round(last.point * yom_ease(anim_t / 0.4)));
    if (anim_t > 0.25) v_mu = "x" + string(last.mult);
    if (anim_t > 0.4) v_tt = string(round(last.total * yom_ease((anim_t - 0.4) / 0.3)));
    hand_lbl = string_upper(last.name);
} else if (state == "play" && shake_t <= 0) {
    var pv = yom_score_hand(sticks, enemy_fx, relics, hands_left == 1);
    v_pt = string(pv.point); v_mu = "x" + string(pv.mult); v_tt = string(pv.total);
    hand_lbl = pv.name + " (preview)";
}
var vals = [v_pt, v_mu, v_tt];
for (var i = 0; i < 3; i++) {
    var big = (i == 2 && pop_total) ? 4 : 3;
    yom_txt(cxs[i] + cws[i] / 2, 420, vals[i], (i == 2 && state == "score" && anim_t > 0.4) ? global.pa_accent : vcol, big, fa_center);
}
if (state == "play" && shake_t > 0) yom_txt(640, 456, "shaking...", global.c_dim, 1, fa_center);
else if (state == "score") {
    var sc = (pop_t > 0) ? 2 + pop_t * 2 : 2;
    yom_txt(640, 456, hand_lbl, global.pa_accent, sc, fa_center);
} else if (hand_lbl != "") yom_txt(640, 456, hand_lbl, global.c_dim, 1, fa_center);

// ไม้เซียมซี 5 ก้านในกระบอก
draw_set_colour(yom_shade(global.pa_tube, -0.5)); draw_ellipse(432, 568, 848, 586, false);
for (var i = 0; i < 5; i++) {
    var sx = 454 + i * 80, sy = held[i] ? 466 : 480, show_v = sticks[i];
    if (tumble[i] && shake_t > 0.15) {
        sx += round(sin(tm * 60 + i * 7) * 3); sy -= round(abs(sin(tm * 22 + i)) * 20); show_v = irandom_range(1, 6);
    } else if (tumble[i] && shake_t > 0) {
        var k = 1 - shake_t / 0.15; sy -= round(abs(cos(k * pi * 1.5)) * (1 - k) * 18);
    }
    var hov = state == "play" && shake_t <= 0 && point_in_rectangle(mouse_x, mouse_y, sx - 6, 462, sx + 58, 612);
    if (held[i]) yom_glow(sx + 26, sy + 40, 50, global.pa_accent, 0.2 + 0.06 * sin(tm * 4));
    // ทรงเซียมซีจริง: หัวแหลมแดง เลขทอง ตัวไม้ไผ่ (yom_draw_stick ใน scr_yom_art)  ค้าง = ยกสูง + ขอบส้ม + ป้าย HELD
    yom_draw_stick(sx, sy, show_v, held[i] ? global.pa_accent : (hov ? global.pa_trim : global.pa_ink), held[i]);
}
var tsx = (shake_t > 0.15) ? round(sin(tm * 50) * 2) : 0;
draw_set_colour(global.pa_tube); draw_rectangle(428 + tsx, 580, 852 + tsx, 624, false);
draw_set_colour(yom_shade(global.pa_tube, 0.12)); draw_rectangle(428 + tsx, 580, 852 + tsx, 583, false);
draw_set_colour(global.pa_trim); draw_rectangle(428 + tsx, 586, 852 + tsx, 589, false); draw_rectangle(428 + tsx, 614, 852 + tsx, 617, false);
for (var dx = 444; dx < 852; dx += 32) { draw_triangle(dx - 8 + tsx, 602, dx + tsx, 594, dx + 8 + tsx, 602, false); draw_triangle(dx - 8 + tsx, 602, dx + tsx, 610, dx + 8 + tsx, 602, false); }
draw_set_colour(yom_shade(global.pa_tube, -0.35)); draw_rectangle(428 + tsx, 620, 852 + tsx, 624, false);
draw_set_halign(fa_center); draw_set_colour(global.c_dim);
yom_txt(640, 630, "Hold " + string(held_count()) + " / " + string(max_hold), global.c_dim, 1, fa_center);

// ปุ่ม (ล็อกระหว่าง animation)
var can = state == "play" && shake_t <= 0;
yom_btn(428, 636, 632, 696, "PLAY HAND", string(hands_left) + " left  [Space]", can);
yom_btn(648, 636, 852, 696, "SHAKE", string(shakes_left) + " left  [R]", can && shakes_left > 0);

// ---- แผงซ้าย: relic (เลื่อนดูได้: ล้อเมาส์บนแผง, ปุ่ม ^ v, หรือแตะโล่ด้านบนเพื่อไปที่ชิ้นนั้น)
var nrel = array_length(relics), rows = 3, maxscroll = max(0, nrel - rows);
relic_scroll = clamp(relic_scroll, 0, maxscroll);
yom_notch(52, 300, 324, 300, 10, global.pa_panel, 0.86, global.c_line);
var rtitle = "RELICS " + string(nrel) + "/" + string(global.yom_rules.maxRelics);
yom_txt(72, 322, rtitle, global.c_hi, min(2, 186 / max(1, string_width(rtitle))), fa_left);
var over_panel = point_in_rectangle(mouse_x, mouse_y, 52, 300, 376, 600);
if (over_panel && mouse_wheel_up()) relic_scroll = max(0, relic_scroll - 1);
if (over_panel && mouse_wheel_down()) relic_scroll = min(maxscroll, relic_scroll + 1);
// ปุ่มเลื่อน 44 x 40 (แตะบนมือถือได้)
var can_up = relic_scroll > 0, can_dn = relic_scroll < maxscroll;
for (var b = 0; b < 2; b++) {
    var bx = 270 + b * 50, en = (b == 0) ? can_up : can_dn;
    var bh = en && point_in_rectangle(mouse_x, mouse_y, bx, 304, bx + 44, 342);
    yom_notch(bx, 304, 44, 38, 5, bh ? global.c_hover : global.c_ink, 0.8, en ? (bh ? global.pa_accent : global.pa_trim) : global.c_line);
    draw_set_colour(en ? global.c_hi : global.c_line);
    if (b == 0) draw_triangle(bx + 14, 330, bx + 30, 330, bx + 22, 316, false);
    else draw_triangle(bx + 14, 316, bx + 30, 316, bx + 22, 330, false);
    if (bh && mouse_check_button_pressed(mb_left)) relic_scroll = clamp(relic_scroll + ((b == 0) ? -1 : 1), 0, maxscroll);
}
// ช่องทั้ง 10 (โล่เล็ก): แตะชิ้นที่มี = เลือกดู
for (var i = 0; i < global.yom_rules.maxRelics; i++) {
    var rx = 70 + i * 29, has = i < nrel;
    yom_relic_icon(rx, 352, 22, 28, has, has && string_char_at(relics[i], 1) == "p", i == relic_sel, tm);
    if (has && mouse_check_button_pressed(mb_left) && point_in_rectangle(mouse_x, mouse_y, rx - 3, 348, rx + 25, 384)) {
        relic_sel = i; if (i < relic_scroll) relic_scroll = i; else if (i >= relic_scroll + rows) relic_scroll = i - rows + 1;
    }
}
// รายการ relic ทีละ 3 ชิ้น (ชื่อ + คำอธิบายได้ 2 บรรทัด)
if (nrel == 0) { draw_set_colour(global.c_dim); draw_text_ext(72, 400, "No relics yet. Clear stage 5 and the boss of each hell for a chance at one.", 16, 290); }
for (var j = 0; j < rows; j++) {
    var ri = relic_scroll + j;
    if (ri >= nrel) break;
    var rl = yom_relic(relics[ri]), cy0 = 394 + j * 66, sel = ri == relic_sel;
    if (sel) yom_notch(62, cy0, 296, 62, 4, global.c_hover, 0.9, global.pa_accent);
    if (mouse_check_button_pressed(mb_left) && point_in_rectangle(mouse_x, mouse_y, 62, cy0, 358, cy0 + 62)) relic_sel = (sel ? -1 : ri);
    yom_relic_icon(70, cy0 + 14, 20, 26, true, string_char_at(relics[ri], 1) == "p", sel, tm);
    yom_txt(100, cy0 + 13, string(ri + 1) + ". " + rl.name, global.pa_trim, 1, fa_left);
    draw_set_colour(global.c_dim); draw_text_ext(100, cy0 + 24, rl.desc, 15, 252);
}
// แถบบอกตำแหน่งเลื่อน
if (maxscroll > 0) {
    draw_set_colour(global.c_ink); draw_rectangle(364, 394, 367, 592, false);
    var th = 198 * rows / nrel, ty = 394 + (198 - th) * relic_scroll / maxscroll;
    draw_set_colour(global.pa_trim); draw_rectangle(364, ty, 367, ty + th, false);
}

// ---- แผงขวา: ศัตรู + ขุม
yom_notch(904, 300, 324, 300, 10, global.pa_panel, 0.86, global.c_line);
yom_txt(928, 330, string_upper(enemy_name), is_boss ? global.pa_boss_eye : global.c_hi, 2, fa_left);
if (is_boss) yom_txt(1204, 330, "BOSS", global.pa_boss_eye, 1, fa_right);
draw_set_colour(global.c_dim); draw_text_ext(928, 350, enemy_effect, 16, 280);
yom_txt(928, 420, string_upper(hell.name), global.pa_trim, 2, fa_left);
yom_txt(928, 446, "Hell " + string(hell_i + 1) + " of 8", global.c_dim, 1, fa_left);
var left_to_boss = global.yom_rules.stages.perHell - 1 - stage_i;
yom_txt(928, 470, is_boss ? "Defeat the boss to leave this hell" : "Boss in " + string(left_to_boss) + " stages", global.c_dim, 1, fa_left);
yom_txt(928, 540, "RUN SCORE", global.c_dim, 1, fa_left);
yom_txt(928, 566, string(run_score), global.c_hi, 2, fa_left);
if (!global.yom_is_web) yom_txt(928, 590, "Test seed " + string(global.yom_seed0), global.c_dim, 1, fa_left);
draw_set_colour(global.c_dim); draw_text_ext(56, 616, "Click a stick (or 1-5) to hold it.", 16, 330);

// ---- ตัวเลขดาเมจ, ป้ายผ่านด่าน, relic ที่ได้
if (float_t > 0) {
    var fk = 1 - float_t / 1.1;
    draw_set_alpha(1 - fk); yom_txt(640 + 60 * fk, 200 - 60 * yom_ease(fk), float_txt, global.pa_accent, 3, fa_center); draw_set_alpha(1);
}
if (state == "clear") {
    var ca = min(1, anim_t * 3) * (anim_t > 1.1 ? (1.4 - anim_t) / 0.3 : 1);
    draw_set_alpha(ca);
    yom_txt(640, 160, (stage_i == global.yom_rules.stages.perHell - 1) ? "HELL CLEARED" : "STAGE CLEARED", global.pa_trim, 4, fa_center);
    draw_set_alpha(1);
}
if (note_t > 0) { draw_set_alpha(min(1, note_t)); yom_txt(640, 250, note, global.pa_eye, 2, fa_center); draw_set_alpha(1); }

// ---- จบรอบ
if (state == "over") {
    var oa = min(1, over_t * 2);
    draw_set_alpha(0.78 * oa); draw_set_colour(global.c_ink); draw_rectangle(0, 0, 1280, 720, false); draw_set_alpha(oa);
    yom_txt(640, 250, result_text, won ? global.pa_trim : global.pa_boss_eye, 4, fa_center);
    yom_txt(640, 320, "Total score " + string(run_score), global.c_hi, 2, fa_center);
    draw_set_alpha(1);
    if (over_t > 0.6 && yom_btn(520, 400, 760, 460, "Back to Menu", "", true)) {
        global.yom_ready = false;   // รอบถัดไปต้องขอ runId ใหม่จากเว็บ
        instance_destroy();
    }
}
draw_set_halign(fa_left);
