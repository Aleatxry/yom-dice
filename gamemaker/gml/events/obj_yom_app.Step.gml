if (screen == "waiting") {
    wait_t++;
    if (global.yom_ready) { screen = "menu"; instance_create_depth(0, 0, -10, obj_yom_play); }
    else if (wait_t > room_speed * 20) { screen = "menu"; } // 20 วินาทีแล้วเว็บไม่ตอบ (เช่น ไม่ได้ล็อกอิน) กลับเมนู
}
