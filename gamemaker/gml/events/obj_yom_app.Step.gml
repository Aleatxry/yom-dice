var dt = min(delta_time / 1000000, 0.05);
tm += dt;
yom_parts_step(dt);   // ละอองไฟของฉาก (ทั้งเมนูและจอเล่น)
if (keyboard_check_pressed(vk_f11) || (keyboard_check(vk_alt) && keyboard_check_pressed(vk_enter))) {
    global.yom_full = global.yom_full ? 0 : 1; yom_apply_fullscreen(); yom_save_prefs();
}
if (screen == "waiting") {
    wait_t += dt;
    if (global.yom_ready) { screen = "menu"; instance_create_depth(0, 0, -10, obj_yom_play); }
    else if (wait_t > 20) { screen = "menu"; } // no answer from the web page after 20 s (e.g. not logged in): back to menu
}
