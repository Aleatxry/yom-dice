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
