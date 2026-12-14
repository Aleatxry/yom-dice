if (global.yom_is_web) {
    var t = yom_poll();
    if (t != "") {
        var m = json_parse(t);
        if (m.type == "wallet") {
            global.yom_addr = is_string(m.address) ? m.address : "";   // "" = ยังไม่ล็อกอิน
        }
        if (m.type == "init") {
            global.run_id     = m.runId;
            global.difficulty = m.difficulty;
            global.owned      = m.owned;
            global.yom_seed0  = m.seed;        // เก็บไว้ส่งกลับตอนจบรอบ
            yom_rng_seed(m.seed);
            global.yom_ready = true;       // เริ่มรอบได้
        }
    }
}
