if (!variable_global_exists("yom_ready")) { global.yom_ready = false; global.yom_is_web = false; }
if (!variable_global_exists("yom_seed0"))  { global.yom_seed0 = 4821; }

state = "wait";   // wait → play → over
sticks = [1,1,1,1,1];
held   = [false,false,false,false,false];
relics = [];                 // รหัส relic ที่ถืออยู่ในรอบนี้ (ธรรมดา) พกเข้ารอบจาก NFT ยังไม่ได้ต่อ (ต้องมีหน้าเลือก)
stage = 1; stage_score = 0; run_score = 0;
hands_left = 0; shakes_left = 0; shakes_per_hand = 3; max_hold = 5; target = 0;
enemy_name = ""; enemy_effect = ""; enemy_fx = [];
last = undefined;            // ผลมือที่ตีล่าสุด
actions = [];                // บันทึกการเล่น: เขย่าใหม่ = มาสก์ก้านที่ค้างไว้ (0–31) · ตีมือ = 32
result_text = "";
note = ""; note_t = 0;       // notice text, e.g. relic obtained

begin_stage = function() {
    var hell = global.yom_rules.hells[stage - 1];
    var p = yom_stage_params(stage - 1, relics);
    hands_left = p.hands; shakes_per_hand = p.shakes; max_hold = p.max_hold;
    stage_score = 0; target = hell.target;
    enemy_name = hell.enemy.name; enemy_fx = hell.enemy.effects; enemy_effect = yom_enemy_text(stage - 1);
};

// ลำดับการสุ่ม (JS ต้องเหมือนกัน): เริ่มมือ = สุ่ม 5 ก้านเรียง 0..4, เขย่าใหม่ = สุ่มเฉพาะก้านที่ไม่ค้างไว้ เรียง 0..4
roll_all = function() {
    for (var i = 0; i < 5; i++) sticks[i] = yom_stick();
    for (var i = 0; i < 5; i++) held[i] = false;
    var p = yom_stage_params(stage - 1, relics);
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
    result_text = _win ? "All 8 hells cleared" : "Fell in hell " + string(stage);
    yom_report_end(_win, stage, run_score, actions);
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
        yom_report_stage(stage, stage_score);
        if (stage >= 8) { end_run(true); return; }
        // ผ่านขุม: อาจได้ relic ธรรมดา (สุ่มจาก seed ของรอบ ตรวจย้อนหลังได้)
        var drop = yom_roll_plain_drop(stage);
        if (drop != "" && array_length(relics) < global.yom_rules.maxRelics) {
            array_push(relics, drop);
            note = "Relic obtained: " + yom_relic(drop).name; note_t = room_speed * 4;
        } else note = "";
        stage++;
        begin_stage();
        roll_all();
    } else if (hands_left <= 0) {
        end_run(false);
    } else {
        var keep = last; roll_all(); last = keep;
    }
};
