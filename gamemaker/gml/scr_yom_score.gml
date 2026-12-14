// scr_yom_score — เครื่องคิดแต้มและกติกา อ่านข้อมูลจาก global.yom_rules (สร้างจาก rules.json โดย scr_yom_data)
// ต้องให้ผลตรงกับ src/game-logic/rules.mjs ทุกค่า (ตรวจด้วย yom_rules_selftest())
// ลำดับคิดแต้ม: แต้ม = ผลรวมไม้(ยกเว้นหน้าที่ศัตรูทำให้เป็น 0) + แต้มฐานมือ + โบนัสแต้มของ relic
//               ตัวคูณ = (ตัวคูณมือ − ศัตรู + โบนัสบวก) × ผลคูณของ relic     รวม = floor(แต้ม × ตัวคูณ)

function yom_counts(_s) {
    var c = array_create(7, 0);
    for (var i = 0; i < array_length(_s); i++) c[_s[i]]++;
    return c;
}

function yom_relic(_id) {
    var rs = global.yom_rules.relics;
    for (var i = 0; i < array_length(rs); i++) if (rs[i].id == _id) return rs[i];
    return undefined;
}

function yom_hand_def(_id) {
    var hs = global.yom_rules.hands;
    for (var i = 0; i < array_length(hs); i++) if (hs[i].id == _id) return hs[i];
    return hs[0];
}

function yom_detect_hand(_s) {
    var c = yom_counts(_s);
    var pairs = 0, three = false, four = false, five = false;
    for (var v = 1; v <= 6; v++) {
        if (c[v] == 5) five = true;
        else if (c[v] == 4) four = true;
        else if (c[v] == 3) three = true;
        else if (c[v] == 2) pairs++;
    }
    var straight = (c[2] == 1 && c[3] == 1 && c[4] == 1 && c[5] == 1 && (c[1] == 1 || c[6] == 1));
    if (five) return "five";
    if (four) return "four";
    if (three && pairs == 1) return "full_house";
    if (straight) return "straight";
    if (three) return "three";
    if (pairs == 2) return "two_pair";
    if (pairs == 1) return "pair";
    return "none";
}

function yom_cond_ok(_c, _s, _hid, _last, _sum) {
    switch (_c.type) {
        case "always": return true;
        case "has_face":
            for (var i = 0; i < array_length(_s); i++) if (_s[i] == _c.n) return true;
            return false;
        case "hand_in":
            for (var i = 0; i < array_length(_c.hands); i++) if (_c.hands[i] == _hid) return true;
            return false;
        case "max_same_ge":
            var cnt = yom_counts(_s), mx = 0;
            for (var v = 1; v <= 6; v++) mx = max(mx, cnt[v]);
            return mx >= _c.k;
        case "all_even":
            for (var i = 0; i < array_length(_s); i++) if ((_s[i] mod 2) != 0) return false;
            return true;
        case "last_hand": return _last;
        case "sum_ge": return _sum >= _c.k;
    }
    return false;
}

// _s = ไม้ 5 ก้าน, _enemy = array effects ของศัตรู, _relics = array รหัส relic, _last = มือสุดท้ายของด่านหรือไม่
// คืน struct { hand, name, point, mult, total }
function yom_score_hand(_s, _enemy, _relics, _last) {
    var hid = yom_detect_hand(_s);
    var h = yom_hand_def(hid);
    var sum = 0;
    for (var i = 0; i < array_length(_s); i++) {
        var zeroed = false;
        for (var j = 0; j < array_length(_enemy); j++)
            if (_enemy[j].type == "zero_face" && _enemy[j].face == _s[i]) zeroed = true;
        if (!zeroed) sum += _s[i];
    }
    var base = h.base, add_point = 0, add_mult = 0, times_mult = 1, mult = h.mult;
    for (var j = 0; j < array_length(_enemy); j++)
        if (_enemy[j].type == "mult_minus") mult = max(1, mult - _enemy[j].n);
    for (var k = 0; k < array_length(_relics); k++) {
        var r = yom_relic(_relics[k]);
        if (!yom_cond_ok(r.cond, _s, hid, _last, sum)) continue;
        for (var e = 0; e < array_length(r.effects); e++) {
            var ef = r.effects[e];
            switch (ef.type) {
                case "add_point": add_point += ef.v; break;
                case "add_mult":  add_mult += ef.v; break;
                case "times_mult": times_mult *= ef.f; break;
                case "add_base":  base += ef.v; break;
                case "per_face":
                    for (var i = 0; i < array_length(_s); i++) {
                        var v = _s[i];
                        var hit = is_string(ef.match) ? ((v mod 2) == 0) : (v == ef.match);
                        if (hit) {
                            if (variable_struct_exists(ef, "add_point")) add_point += ef.add_point;
                            if (variable_struct_exists(ef, "add_mult"))  add_mult += ef.add_mult;
                        }
                    }
                    break;
            }
        }
    }
    var point = sum + base + add_point;
    var m = (mult + add_mult) * times_mult;
    return { hand: hid, name: h.name, point: point, mult: m, total: floor(point * m) };
}

// โครงด่าน: 1 ขุม = 10 ด่าน (_k = 0..8 ศัตรูธรรมดา, _k = 9 บอส) _h = ลำดับขุมเริ่มจาก 0
// คืน struct { boss, enemy (name, effects), target } ต้องตรงกับ stageInfo ใน rules.mjs
function yom_stage_info(_h, _k) {
    var R = global.yom_rules, hell = R.hells[_h];
    if (_k == R.stages.perHell - 1) return { boss: true, enemy: hell.boss, target: hell.bossTarget };
    return { boss: false, enemy: R.enemies[(_h + _k) mod array_length(R.enemies)], target: hell.target + hell.step * _k };
}

// คืน struct { hands, shakes, max_hold }
function yom_stage_params(_h, _k, _relics) {
    var info = yom_stage_info(_h, _k);
    var base = info.boss ? global.yom_rules.stages.boss : global.yom_rules.stages.normal;
    var hands = base.hands, shakes = base.shakes, hold = 5;
    for (var k = 0; k < array_length(_relics); k++) {
        var r = yom_relic(_relics[k]);
        for (var e = 0; e < array_length(r.effects); e++) {
            if (r.effects[e].type == "extra_hand")  hands  += r.effects[e].v;
            if (r.effects[e].type == "extra_shake") shakes += r.effects[e].v;
        }
    }
    var en = info.enemy.effects;
    for (var e = 0; e < array_length(en); e++) {
        if (en[e].type == "hands_minus")  hands  -= en[e].n;
        if (en[e].type == "shakes_minus") shakes -= en[e].n;
        if (en[e].type == "max_hold")     hold = min(hold, en[e].n);
    }
    return { hands: max(1, hands), shakes: max(0, shakes), max_hold: hold };
}

// ผ่านด่านที่ 5 หรือบอสของขุม (ยกเว้นบอสขุมสุดท้าย) จะสุ่ม relic ธรรมดา
function yom_drop_after(_h, _k) {
    var R = global.yom_rules, last = R.stages.perHell - 1;
    return (_k == 4 || _k == last) && !(_h == array_length(R.hells) - 1 && _k == last);
}

// _hellNo = เลขขุม 1..8 คืนรหัส relic หรือ "" ถ้าไม่ได้
// เรียก yom_rng_next() 1 ครั้งตัดสินว่าได้ไหม ถ้าได้เรียกอีก 1 ครั้งเลือกชิ้น (ลำดับต้องตรง JS)
function yom_roll_plain_drop(_hellNo) {
    var chance = global.yom_rules.plainDrop[_hellNo - 1];
    if ((yom_rng_next() mod 100) >= chance) return "";
    var plain = [], rs = global.yom_rules.relics;
    for (var i = 0; i < array_length(rs); i++) if (rs[i].kind == "plain") array_push(plain, rs[i].id);
    return plain[yom_rng_next() mod array_length(plain)];
}

// ข้อความอธิบายเอฟเฟกต์ของศัตรู (_effects = array effects)
function yom_enemy_text(_effects) {
    var t = "";
    for (var e = 0; e < array_length(_effects); e++) t += (e > 0 ? " | " : "") + _effects[e].text;
    return t;
}
