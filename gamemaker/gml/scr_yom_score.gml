// scr_yom_score — คิดแต้มมือ ***ค่าชั่วคราว ไม่ใช่กติกาจริง*** (ทีมยังไม่ได้ยืนยันตารางมือ)
// กติกาจริงเข้ามาแก้ไฟล์นี้ไฟล์เดียว แล้วต้องมีฝั่ง JS ที่ให้ผลตรงกันทุกค่า (backend ใช้เล่นซ้ำตรวจผล)
// สูตร: แต้ม = ผลรวมไม้ + แต้มฐานของมือ  /  รวม = floor(แต้ม × ตัวคูณ)  (ตรงกับตัวอย่าง 38 × 3 = 114)

// นับจำนวนไม้แต่ละเลข 1–6 → array ยาว 7 (ช่อง 0 ไม่ใช้)
function yom_counts(_s) {
    var c = array_create(7, 0);
    for (var i = 0; i < array_length(_s); i++) c[_s[i]]++;
    return c;
}

// คืน struct { name, base, mult } ของมือ ตารางชั่วคราว
function yom_eval(_s) {
    var c = yom_counts(_s);
    var pairs = 0, three = false, four = false, five = false;
    for (var v = 1; v <= 6; v++) {
        if (c[v] == 5) five = true;
        else if (c[v] == 4) four = true;
        else if (c[v] == 3) three = true;
        else if (c[v] == 2) pairs++;
    }
    var straight = false;
    if (c[2]==1 && c[3]==1 && c[4]==1 && c[5]==1 && (c[1]==1 || c[6]==1)) straight = true;

    if (five)             return { name: "ห้าเหมือน",  base: 100, mult: 8 };
    if (four)             return { name: "สี่เหมือน",   base: 60,  mult: 5 };
    if (three && pairs==1)return { name: "สามคู่สอง",   base: 40,  mult: 3 };
    if (straight)         return { name: "เรียง",        base: 40,  mult: 4 };
    if (three)            return { name: "สามเหมือน",   base: 30,  mult: 3 };
    if (pairs == 2)       return { name: "สองคู่",       base: 20,  mult: 2 };
    if (pairs == 1)       return { name: "หนึ่งคู่",     base: 10,  mult: 2 };
    return                       { name: "ไม่มีมือ",     base: 5,   mult: 1 };
}

function yom_sum(_s) {
    var t = 0;
    for (var i = 0; i < array_length(_s); i++) t += _s[i];
    return t;
}

// คืน struct { name, point, mult, total }
function yom_score_hand(_s) {
    var e = yom_eval(_s);
    var p = yom_sum(_s) + e.base;
    return { name: e.name, point: p, mult: e.mult, total: floor(p * e.mult) };
}
