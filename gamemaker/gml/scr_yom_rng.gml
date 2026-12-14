// scr_yom_rng — ตัวสุ่ม xorshift32 ต้องตรงกับฝั่ง JS (backend) ทุกบิต
// ห้ามใช้ random()/irandom() ของ GameMaker กับการสุ่มไม้เซียมซีเด็ดขาด
// ค่าทดสอบ: seed 4821 → เลขดิบ 1225575672, 3269931665, 2987727275, 892229211, 55344265
//                     → ไม้ที่ได้ 1, 6, 6, 4, 2

function yom_rng_seed(_seed) {
    global.yom_x = _seed & $FFFFFFFF;
    if (global.yom_x == 0) global.yom_x = 1; // xorshift ห้ามเริ่มที่ 0
}

function yom_rng_next() {
    var _v = global.yom_x;   // ห้ามตั้งชื่อ x: เป็นตัวแปรในตัวของ GameMaker
    _v = (_v ^ (_v << 13)) & $FFFFFFFF; // GML ใช้จำนวนเต็ม 64 บิต ต้องตัดเหลือ 32 บิตทุกครั้ง
    _v = _v ^ (_v >> 17);
    _v = (_v ^ (_v << 5)) & $FFFFFFFF;
    global.yom_x = _v;
    return _v;
}

// ไม้เซียมซีหมายเลข 1–6
function yom_stick() {
    return (yom_rng_next() mod 6) + 1;
}

// เรียกครั้งเดียวตอนเริ่มเกมโหมดพัฒนา ถ้าค่าไม่ตรง แปลว่าตัวสุ่มไม่ตรงกับ backend
function yom_rng_selftest() {
    yom_rng_seed(4821);
    var want_raw = [1225575672, 3269931665, 2987727275, 892229211, 55344265];
    var want_stick = [1, 6, 6, 4, 2];
    for (var i = 0; i < 5; i++) {
        var r = yom_rng_next();
        if (r != want_raw[i] || ((r mod 6) + 1) != want_stick[i]) {
            show_debug_message("YOM RNG SELFTEST FAIL at " + string(i) + ": got " + string(r));
            return false;
        }
    }
    show_debug_message("YOM RNG SELFTEST OK");
    return true;
}
