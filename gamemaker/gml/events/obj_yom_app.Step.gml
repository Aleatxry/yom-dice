if (screen == "waiting") {
    wait_t++;
    if (global.yom_ready) { screen = "menu"; instance_create_depth(0, 0, -10, obj_yom_play); }
    else if (wait_t > game_get_speed(gamespeed_fps) * 20) { screen = "menu"; } // no answer from the web page after 20 s (e.g. not logged in): back to menu
}
