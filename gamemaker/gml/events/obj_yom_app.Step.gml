var dt = min(delta_time / 1000000, 0.05);
tm += dt;
yom_parts_step(dt);   // ละอองไฟของฉาก (ทั้งเมนูและจอเล่น)
// HTML5: ขยาย canvas ให้เต็มหน้าต่างเบราว์เซอร์ คงสัดส่วน 16:9 (ภาพในเกมยังวาดที่ 1280 x 720 แล้วยืดตาม)
if (os_browser != browser_not_a_browser && (browser_width != web_w || browser_height != web_h)) {
    web_w = browser_width; web_h = browser_height;
    var ws = min(web_w / 1280, web_h / 720);
    window_set_size(max(320, floor(1280 * ws)), max(180, floor(720 * ws)));
    window_center();
}
if (keyboard_check_pressed(vk_f11) || (keyboard_check(vk_alt) && keyboard_check_pressed(vk_enter))) {
    global.yom_full = global.yom_full ? 0 : 1; yom_apply_fullscreen(); yom_save_prefs();
}
if (screen == "waiting") {
    wait_t += dt;
    if (global.yom_ready) { screen = "menu"; instance_create_depth(0, 0, -10, obj_yom_play); }
    else if (wait_t > 20) { screen = "menu"; } // no answer from the web page after 20 s (e.g. not logged in): back to menu
}
