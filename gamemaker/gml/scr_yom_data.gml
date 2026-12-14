// scr_yom_data — ***สร้างอัตโนมัติจาก src/game-logic/rules.json ด้วย npm run gen:gml ห้ามแก้ไฟล์นี้ตรงๆ***
// (Script asset) ใส่ใน GameMaker ชื่อ scr_yom_data เรียก yom_data_init() ตอนเริ่มเกม
function yom_data_init() {
    global.yom_rules = json_parse('{"_note":"Single source of game rules. ALL VALUES ARE PLACEHOLDERS until the team confirms. GML is generated from this file with `npm run gen:gml`; do not edit the GML data file by hand.","maxRelics":10,"plainDrop":[40,40,38,36,34,30,25],"hands":[{"id":"none","name":"No Hand","base":5,"mult":1},{"id":"pair","name":"Pair","base":10,"mult":2},{"id":"two_pair","name":"Two Pair","base":20,"mult":2},{"id":"three","name":"Three of a Kind","base":30,"mult":3},{"id":"straight","name":"Straight","base":40,"mult":4},{"id":"full_house","name":"Full House","base":40,"mult":3},{"id":"four","name":"Four of a Kind","base":60,"mult":5},{"id":"five","name":"Five of a Kind","base":100,"mult":8}],"hells":[{"name":"Sanjiva","target":150,"hands":4,"shakes":3,"enemy":{"name":"Hell Warden","effects":[{"type":"zero_face","face":1,"text":"Sticks showing 1 score 0"}]}},{"name":"Kalasutta","target":220,"hands":4,"shakes":3,"enemy":{"name":"Tormented Soul","effects":[{"type":"max_hold","n":2,"text":"Hold at most 2 sticks"}]}},{"name":"Sanghata","target":300,"hands":4,"shakes":3,"enemy":{"name":"Hundred Shadows","effects":[{"type":"mult_minus","n":1,"text":"Multiplier -1"}]}},{"name":"Roruva","target":390,"hands":4,"shakes":3,"enemy":{"name":"Fire Vulture","effects":[{"type":"shakes_minus","n":1,"text":"Shakes -1"}]}},{"name":"Maharoruva","target":490,"hands":4,"shakes":3,"enemy":{"name":"Hell Keeper","effects":[{"type":"zero_face","face":6,"text":"Sticks showing 6 score 0"}]}},{"name":"Tapana","target":600,"hands":4,"shakes":3,"enemy":{"name":"Scorched Ghost","effects":[{"type":"hands_minus","n":1,"text":"Hands -1"}]}},{"name":"Mahatapana","target":730,"hands":4,"shakes":3,"enemy":{"name":"Gatekeeper","effects":[{"type":"max_hold","n":1,"text":"Hold only 1 stick"}]}},{"name":"Avici","target":880,"hands":4,"shakes":3,"enemy":{"name":"Lord Yama","effects":[{"type":"max_hold","n":2,"text":"Hold at most 2 sticks"},{"type":"zero_face","face":1,"text":"Sticks showing 1 score 0"}]}}],"relics":[{"id":"n1","kind":"nft","token":1,"name":"Even Takrut","desc":"Even sticks: +3 points each","cond":{"type":"always"},"effects":[{"type":"per_face","match":"even","add_point":3}]},{"id":"n2","kind":"nft","token":2,"name":"Cowrie Charm","desc":"+1 shake per hand","cond":{"type":"always"},"effects":[{"type":"extra_shake","v":1}]},{"id":"n3","kind":"nft","token":3,"name":"Yantra Cloth","desc":"Pair or Two Pair: +1 multiplier","cond":{"type":"hand_in","hands":["pair","two_pair"]},"effects":[{"type":"add_mult","v":1}]},{"id":"n4","kind":"nft","token":4,"name":"Six-Faced Amulet","desc":"Sticks showing 6: +6 points each","cond":{"type":"always"},"effects":[{"type":"per_face","match":6,"add_point":6}]},{"id":"n5","kind":"nft","token":5,"name":"Prayer Beads","desc":"+1 hand per hell","cond":{"type":"always"},"effects":[{"type":"extra_hand","v":1}]},{"id":"n6","kind":"nft","token":6,"name":"Black Cat","desc":"Sticks showing 1: +1 multiplier each","cond":{"type":"always"},"effects":[{"type":"per_face","match":1,"add_mult":1}]},{"id":"n7","kind":"nft","token":7,"name":"Yama\'s Staff","desc":"3 or more of the same number: multiplier x1.5","cond":{"type":"max_same_ge","k":3},"effects":[{"type":"times_mult","f":1.5}]},{"id":"n8","kind":"nft","token":8,"name":"Order Compass","desc":"Straight: +60 base points","cond":{"type":"hand_in","hands":["straight"]},"effects":[{"type":"add_base","v":60}]},{"id":"n9","kind":"nft","token":9,"name":"Yama\'s Scales","desc":"Last hand of a hell: multiplier x2","cond":{"type":"last_hand"},"effects":[{"type":"times_mult","f":2}]},{"id":"n10","kind":"nft","token":10,"name":"Heart of Return","desc":"Survive one defeat per run, return with 1 hand","cond":{"type":"always"},"effects":[{"type":"revive"}]},{"id":"p1","kind":"plain","name":"Six Cowrie","desc":"Has a 6: +6 points","cond":{"type":"has_face","n":6},"effects":[{"type":"add_point","v":6}]},{"id":"p2","kind":"plain","name":"Twin Incense","desc":"All sticks even: +2 multiplier","cond":{"type":"all_even"},"effects":[{"type":"add_mult","v":2}]},{"id":"p3","kind":"plain","name":"Withered Leaf","desc":"Stick total 20 or more: +15 points","cond":{"type":"sum_ge","k":20},"effects":[{"type":"add_point","v":15}]},{"id":"p4","kind":"plain","name":"Two Coin","desc":"Has a 2: +1 multiplier","cond":{"type":"has_face","n":2},"effects":[{"type":"add_mult","v":1}]},{"id":"p5","kind":"plain","name":"Snuffed Lantern","desc":"Two Pair: +2 multiplier","cond":{"type":"hand_in","hands":["two_pair"]},"effects":[{"type":"add_mult","v":2}]},{"id":"p6","kind":"plain","name":"Last Breath","desc":"Last hand of a hell: +20 points","cond":{"type":"last_hand"},"effects":[{"type":"add_point","v":20}]}]}');
}

// ค่าทดสอบ: JS เป็นตัวคำนวณ GML ต้องได้เท่ากัน เรียก yom_rules_selftest() ดู Output ต้องเห็น "YOM RULES SELFTEST OK"
function yom_rules_selftest() {
    global.yom_bad = 0; // ฟังก์ชันซ้อนใน GML ไม่เห็นตัวแปร local ของฟังก์ชันนอก จึงใช้ตัวแปร global
    var yom_t = function(_s, _en, _rel, _last, _hand, _total) {
        var r = yom_score_hand(_s, _en, _rel, _last);
        if (r.hand != _hand || r.total != _total) { global.yom_bad++; show_debug_message("FAIL score " + json_stringify(_s) + " got " + r.hand + "/" + string(r.total) + " want " + _hand + "/" + string(_total)); }
    };
    var yom_tp = function(_h, _rel, _hands, _shakes, _hold) {
        var p = yom_stage_params(_h, _rel);
        if (p.hands != _hands || p.shakes != _shakes || p.max_hold != _hold) { global.yom_bad++; show_debug_message("FAIL stage params hell " + string(_h)); }
    };
    yom_t([1, 2, 1, 3, 1], [], [], false, "three", 114);
    yom_t([1, 2, 1, 3, 1], global.yom_rules.hells[0].enemy.effects, [], false, "three", 105);
    yom_t([6, 6, 2, 3, 4], [], ["n4"], false, "pair", 86);
    yom_t([6, 6, 2, 3, 4], [], ["n9"], true, "pair", 124);
    yom_t([2, 2, 2, 4, 6], [], ["n7", "n1"], false, "three", 274);
    yom_t([1, 1, 1, 2, 3], [], ["n6"], false, "three", 228);
    yom_t([2, 3, 4, 5, 6], global.yom_rules.hells[2].enemy.effects, ["n8"], false, "straight", 360);
    yom_t([4, 4, 4, 4, 4], [], ["p2", "p3"], false, "five", 1350);
    yom_t([3, 3, 3, 5, 5], [], ["n3", "n7"], false, "full_house", 265);
    yom_tp(0, [], 4, 3, 5);
    yom_tp(0, ["n5", "n2"], 5, 4, 5);
    yom_tp(3, [], 4, 2, 5);
    yom_tp(3, ["n5", "n2"], 5, 3, 5);
    yom_tp(5, [], 3, 3, 5);
    yom_tp(5, ["n5", "n2"], 4, 4, 5);
    yom_tp(7, [], 4, 3, 2);
    yom_tp(7, ["n5", "n2"], 5, 4, 2);
    // relic ธรรมดาที่ดรอปจาก seed 4821 ผ่านขุม 1..7 (ว่าง = ไม่ได้)
    yom_rng_seed(4821);
    var want = ["", "", "", "p2", "p5", "", ""];
    for (var i = 0; i < 7; i++) {
        var got = yom_roll_plain_drop(i + 1);
        if (got != want[i]) { global.yom_bad++; show_debug_message("FAIL drop stage " + string(i + 1) + " got '" + got + "' want '" + want[i] + "'"); }
    }
    show_debug_message(global.yom_bad == 0 ? "YOM RULES SELFTEST OK" : "YOM RULES SELFTEST FAILED: " + string(global.yom_bad));
    return global.yom_bad == 0;
}
