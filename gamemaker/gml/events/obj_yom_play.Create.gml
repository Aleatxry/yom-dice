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
