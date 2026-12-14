// obj_yom_play — จอเล่น (ห้อง 360 × 720) แยกเป็น event ตามหัวข้อ
// กติกา/ศัตรู/relic อ่านจาก global.yom_rules (สร้างจาก rules.json ***ค่าทั้งหมดเป็นร่างชั่วคราว***)
// Needs a font asset named fnt_main (see SETUP.md)

// ===== Create event =====
if (!variable_global_exists("yom_ready")) { global.yom_ready = false; global.yom_is_web = false; }
if (!variable_global_exists("yom_seed0"))  { global.yom_seed0 = 4821; }

state = "wait";   // wait → play → over
sticks = [1,1,1,1,1];
held   = [false,false,false,false,false];
relics = [];                 // รหัส relic ที่ถืออยู่ในรอบนี้ (ธรรมดา) พกเข้ารอบจาก NFT ยังไม่ได้ต่อ (ต้องมีหน้าเลือก)
hell_i = 0; stage_i = 0;   // ขุม 0..7, ด่านในขุม 0..9 (9 = บอส)
is_boss = false; stage_score = 0; run_score = 0;
hands_left = 0; shakes_left = 0; shakes_per_hand = 3; max_hold = 5; target = 0;
enemy_name = ""; enemy_effect = ""; enemy_fx = [];
last = undefined;            // ผลมือที่ตีล่าสุด
actions = [];                // บันทึกการเล่น: เขย่าใหม่ = มาสก์ก้านที่ค้างไว้ (0–31) · ตีมือ = 32
result_text = "";
note = ""; note_t = 0;       // notice text, e.g. relic obtained

begin_stage = function() {
    var info = yom_stage_info(hell_i, stage_i);
    var p = yom_stage_params(hell_i, stage_i, relics);
    hands_left = p.hands; shakes_per_hand = p.shakes; max_hold = p.max_hold;
    stage_score = 0; target = info.target; is_boss = info.boss;
    enemy_name = info.enemy.name; enemy_fx = info.enemy.effects; enemy_effect = yom_enemy_text(info.enemy.effects);
};

// ลำดับการสุ่ม (JS ต้องเหมือนกัน): เริ่มมือ = สุ่ม 5 ก้านเรียง 0..4, เขย่าใหม่ = สุ่มเฉพาะก้านที่ไม่ค้างไว้ เรียง 0..4
roll_all = function() {
    for (var i = 0; i < 5; i++) sticks[i] = yom_stick();
    for (var i = 0; i < 5; i++) held[i] = false;
    var p = yom_stage_params(hell_i, stage_i, relics);
    shakes_left = p.shakes;
    last = undefined;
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
    for (var i = 0; i < 5; i++) if (!held[i]) sticks[i] = yom_stick();
    shakes_left--;
};

end_run = function(_win) {
    state = "over";
    result_text = _win ? "All 8 hells cleared" : "Fell in hell " + string(hell_i + 1);
    yom_report_end(_win, hell_i + 1, run_score, actions);
    yom_record_run(_win, run_score);
};

play_hand = function() {
    var r = yom_score_hand(sticks, enemy_fx, relics, hands_left == 1);
    last = r;
    array_push(actions, 32);
    stage_score += r.total;
    run_score   += r.total;
    hands_left--;
    if (stage_score >= target) {
        var last_stage = global.yom_rules.stages.perHell - 1;
        if (stage_i == last_stage) yom_report_stage(hell_i + 1, run_score);   // รายงานเมื่อจบขุม
        if (hell_i == array_length(global.yom_rules.hells) - 1 && stage_i == last_stage) { end_run(true); return; }
        // ผ่านด่านที่ 5 หรือบอส: อาจได้ relic ธรรมดา (สุ่มจาก seed ของรอบ ตรวจย้อนหลังได้)
        note = "";
        if (yom_drop_after(hell_i, stage_i)) {
            var drop = yom_roll_plain_drop(hell_i + 1);
            if (drop != "" && array_length(relics) < global.yom_rules.maxRelics) {
                array_push(relics, drop);
                note = "Relic obtained: " + yom_relic(drop).name; note_t = game_get_speed(gamespeed_fps) * 4;
            }
        }
        stage_i++;
        if (stage_i >= global.yom_rules.stages.perHell) { stage_i = 0; hell_i++; }
        begin_stage();
        roll_all();
    } else if (hands_left <= 0) {
        end_run(false);
    } else {
        var keep = last; roll_all(); last = keep;
    }
};

// ===== Step event =====
if (note_t > 0) note_t--;
if (state == "wait") {
    // บนเว็บรอ init จากหน้าเว็บ ในโหมดทดสอบใน GameMaker เริ่มเองด้วย seed 4821
    if (global.yom_ready || !global.yom_is_web) {
        if (!global.yom_is_web) { yom_rng_seed(4821); global.yom_seed0 = 4821; global.run_id = "dev"; }
        begin_stage();
        roll_all();
        state = "play";
    }
}
else if (state == "play" && mouse_check_button_pressed(mb_left)) {
    // แตะก้านเพื่อค้างไว้/ปล่อย (ศัตรูบางตัวจำกัดจำนวนก้านที่ค้างได้)
    for (var i = 0; i < 5; i++) {
        var sx = 20 + i * 64;
        if (point_in_rectangle(mouse_x, mouse_y, sx, 322, sx + 44, 470)) {
            if (held[i]) held[i] = false;
            else if (held_count() < max_hold) held[i] = true;
        }
    }
    if (point_in_rectangle(mouse_x, mouse_y, 16, 596, 174, 652)) play_hand();           // ตีมือ
    else if (point_in_rectangle(mouse_x, mouse_y, 186, 596, 344, 652)) reroll();        // เขย่าใหม่
}

// ===== Draw event =====
yom_use_font();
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
var _fr = clamp(stage_score / target, 0, 1);
draw_set_color(global.c_line);  draw_rectangle(16, 214, 344, 226, false);
draw_set_color(global.c_ember); draw_rectangle(16, 214, 16 + 328 * _fr, 226, false);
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
