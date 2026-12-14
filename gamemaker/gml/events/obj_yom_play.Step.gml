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
