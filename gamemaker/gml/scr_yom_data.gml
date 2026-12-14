// scr_yom_data — ***สร้างอัตโนมัติจาก src/game-logic/rules.json ด้วย npm run gen:gml ห้ามแก้ไฟล์นี้ตรงๆ***
// (Script asset) ใส่ใน GameMaker ชื่อ scr_yom_data เรียก yom_data_init() ตอนเริ่มเกม
function yom_data_init() {
    global.yom_rules = json_parse('{"_note":"แหล่งข้อมูลกติกาเดียว (ค่าทั้งหมดเป็น ***ร่างชั่วคราว*** รอทีมยืนยัน) GML สร้างจากไฟล์นี้ด้วย npm run gen:gml อย่าแก้ GML ตรงๆ","maxRelics":10,"plainDrop":[40,40,38,36,34,30,25],"hands":[{"id":"none","th":"ไม่มีมือ","base":5,"mult":1},{"id":"pair","th":"หนึ่งคู่","base":10,"mult":2},{"id":"two_pair","th":"สองคู่","base":20,"mult":2},{"id":"three","th":"สามเหมือน","base":30,"mult":3},{"id":"straight","th":"เรียง","base":40,"mult":4},{"id":"full_house","th":"สามคู่สอง","base":40,"mult":3},{"id":"four","th":"สี่เหมือน","base":60,"mult":5},{"id":"five","th":"ห้าเหมือน","base":100,"mult":8}],"hells":[{"th":"สัญชีวะ","target":150,"hands":4,"shakes":3,"enemy":{"th":"ผู้คุมนรก","effects":[{"type":"zero_face","face":1,"th":"หน้า 1 ไม่นับแต้ม"}]}},{"th":"กาฬสุตตะ","target":220,"hands":4,"shakes":3,"enemy":{"th":"วิญญาณทรมาน","effects":[{"type":"max_hold","n":2,"th":"ค้างไม้ได้ไม่เกิน 2 ก้าน"}]}},{"th":"สังฆาตะ","target":300,"hands":4,"shakes":3,"enemy":{"th":"ร้อยเงา","effects":[{"type":"mult_minus","n":1,"th":"ตัวคูณ −1"}]}},{"th":"โรรุวะ","target":390,"hands":4,"shakes":3,"enemy":{"th":"อีแร้งไฟ","effects":[{"type":"shakes_minus","n":1,"th":"เขย่าใหม่ −1 ครั้ง"}]}},{"th":"มหาโรรุวะ","target":490,"hands":4,"shakes":3,"enemy":{"th":"นายนิรยบาล","effects":[{"type":"zero_face","face":6,"th":"หน้า 6 ไม่นับแต้ม"}]}},{"th":"ตาปนะ","target":600,"hands":4,"shakes":3,"enemy":{"th":"เปรตร้อน","effects":[{"type":"hands_minus","n":1,"th":"จำนวนมือ −1"}]}},{"th":"มหาตาปนะ","target":730,"hands":4,"shakes":3,"enemy":{"th":"ผู้เฝ้าประตู","effects":[{"type":"max_hold","n":1,"th":"ค้างไม้ได้ 1 ก้านเท่านั้น"}]}},{"th":"อเวจี","target":880,"hands":4,"shakes":3,"enemy":{"th":"พญายม","effects":[{"type":"max_hold","n":2,"th":"ค้างไม้ได้ไม่เกิน 2 ก้าน"},{"type":"zero_face","face":1,"th":"หน้า 1 ไม่นับแต้ม"}]}}],"relics":[{"id":"n1","kind":"nft","token":1,"th":"ตะกรุดเลขคู่","desc":"ก้านเลขคู่ +3 แต้มต่อก้าน","cond":{"type":"always"},"effects":[{"type":"per_face","match":"even","add_point":3}]},{"id":"n2","kind":"nft","token":2,"th":"เบี้ยแก้","desc":"เขย่าใหม่ +1 ครั้งต่อมือ","cond":{"type":"always"},"effects":[{"type":"extra_shake","v":1}]},{"id":"n3","kind":"nft","token":3,"th":"ผ้ายันต์","desc":"มือคู่/สองคู่ ตัวคูณ +1","cond":{"type":"hand_in","hands":["pair","two_pair"]},"effects":[{"type":"add_mult","v":1}]},{"id":"n4","kind":"nft","token":4,"th":"พระหน้าหก","desc":"ก้านเลข 6 +6 แต้มต่อก้าน","cond":{"type":"always"},"effects":[{"type":"per_face","match":6,"add_point":6}]},{"id":"n5","kind":"nft","token":5,"th":"ลูกประคำ","desc":"มือ +1 ต่อด่าน","cond":{"type":"always"},"effects":[{"type":"extra_hand","v":1}]},{"id":"n6","kind":"nft","token":6,"th":"แมวดำ","desc":"ก้านเลข 1 ให้ตัวคูณ +1 ต่อก้าน","cond":{"type":"always"},"effects":[{"type":"per_face","match":1,"add_mult":1}]},{"id":"n7","kind":"nft","token":7,"th":"ไม้เท้ายมบาล","desc":"มีเลขเดียวกันตั้งแต่ 3 ก้าน ตัวคูณ ×1.5","cond":{"type":"max_same_ge","k":3},"effects":[{"type":"times_mult","f":1.5}]},{"id":"n8","kind":"nft","token":8,"th":"เข็มทิศเรียง","desc":"มือเรียง แต้มฐาน +60","cond":{"type":"hand_in","hands":["straight"]},"effects":[{"type":"add_base","v":60}]},{"id":"n9","kind":"nft","token":9,"th":"ตาชั่งพญายม","desc":"มือสุดท้ายของด่าน ตัวคูณ ×2","cond":{"type":"last_hand"},"effects":[{"type":"times_mult","f":2}]},{"id":"n10","kind":"nft","token":10,"th":"ดวงใจคืนชีพ","desc":"แพ้แล้วรอด 1 ครั้งต่อรอบ (ยังไม่ได้ทำในเกม)","cond":{"type":"always"},"effects":[{"type":"revive"}]},{"id":"p1","kind":"plain","th":"เบี้ยหก","desc":"มีเลข 6 → +6 แต้ม","cond":{"type":"has_face","n":6},"effects":[{"type":"add_point","v":6}]},{"id":"p2","kind":"plain","th":"ธูปคู่","desc":"เลขคู่ทั้งหมด → ตัวคูณ +2","cond":{"type":"all_even"},"effects":[{"type":"add_mult","v":2}]},{"id":"p3","kind":"plain","th":"ใบไม้เหี่ยว","desc":"ผลรวมไม้ ≥ 20 → +15 แต้ม","cond":{"type":"sum_ge","k":20},"effects":[{"type":"add_point","v":15}]},{"id":"p4","kind":"plain","th":"เหรียญสอง","desc":"มีเลข 2 → ตัวคูณ +1","cond":{"type":"has_face","n":2},"effects":[{"type":"add_mult","v":1}]},{"id":"p5","kind":"plain","th":"ตะเกียงดับ","desc":"สองคู่ → ตัวคูณ +2","cond":{"type":"hand_in","hands":["two_pair"]},"effects":[{"type":"add_mult","v":2}]},{"id":"p6","kind":"plain","th":"ลมหายใจสุดท้าย","desc":"มือสุดท้ายของด่าน → +20 แต้ม","cond":{"type":"last_hand"},"effects":[{"type":"add_point","v":20}]}]}');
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
