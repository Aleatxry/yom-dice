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
