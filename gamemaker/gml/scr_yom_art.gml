// scr_yom_art — ฉาก "Cathedral Crimson" + เอฟเฟกต์ (Script asset) วาดด้วยโค้ดทั้งหมด รอภาพจริงจากเพื่อนมาแทนศัตรู
// ฉากวาดลง surface ครึ่งความละเอียด (640 x 360) แล้วขยาย 2 เท่าให้เป็นพิกเซลแบบเรโทร ตัวหนังสือวาดทีหลังที่ความละเอียดเต็ม (1280 x 720)
// ใช้ random()/irandom() ของ GameMaker ได้กับงานภาพเท่านั้น ห้ามเรียก yom_rng_* ในไฟล์นี้ (ตัวสุ่มไม้ต้องเล่นซ้ำได้ฝั่ง backend)

#macro YOM_LW 640
#macro YOM_LH 360

function yom_art_init() {
    if (variable_global_exists("yom_art_ready")) return;
    global.yom_art_ready = true;
    global.pa_bg0   = make_color_rgb(29, 18, 23);
    global.pa_bg1   = make_color_rgb(43, 21, 28);
    global.pa_tube  = make_color_rgb(58, 29, 34);
    global.pa_trim  = make_color_rgb(168, 133, 74);
    global.pa_glass = [make_color_rgb(122, 34, 48), make_color_rgb(154, 90, 40), make_color_rgb(74, 42, 92), make_color_rgb(106, 42, 58)];
    global.pa_accent = make_color_rgb(217, 100, 63);
    global.pa_stick  = make_color_rgb(216, 201, 173);
    global.pa_tip    = make_color_rgb(142, 42, 42);
    global.pa_ink    = make_color_rgb(58, 26, 20);
    global.pa_text   = make_color_rgb(232, 217, 192);
    global.pa_dim    = make_color_rgb(160, 138, 122);
    global.pa_panel  = make_color_rgb(36, 20, 26);
    global.pa_line   = make_color_rgb(92, 58, 58);
    global.pa_bar    = make_color_rgb(192, 85, 58);
    global.pa_enemy  = make_color_rgb(43, 24, 32);
    global.pa_eye    = make_color_rgb(255, 179, 71);
    global.pa_boss_eye = make_color_rgb(255, 84, 60);
    global.pa_bone   = make_color_rgb(205, 191, 159);
    global.pa_white  = make_color_rgb(244, 239, 230);
    global.yom_art_surf = -1;
    global.yom_parts = [];
    // เงาศัตรู 24 x 28 (ครึ่งซ้าย สะท้อนเป็นขวา): # ตัว, h ไฮไลต์, d มืด, e ตา, c กรงเล็บ — ภาพจริงของเพื่อนจะมาแทน
    var half = ["..#.........", "..##........", "...##.......", "....##..####", ".....#######", "....########", "....###ee###",
        "....########", ".....####ddd", "......######", "....hh######", "..hh########", ".###########", "############",
        "###.########", "###.########", "##..########", "##..########", "#...########", "#c..########", "cc..########",
        "....########", "...#########", "...#########", "..##########", "..##########", ".###########", "############"];
    global.yom_enemy_map = [];
    for (var r = 0; r < array_length(half); r++) {
        var hs = half[r], s = hs;
        for (var k = string_length(hs); k >= 1; k--) s += string_char_at(hs, k);
        array_push(global.yom_enemy_map, s);
    }
}

function yom_shade(_c, _f) { return (_f < 0) ? merge_colour(_c, c_black, -_f) : merge_colour(_c, c_white, _f); }
function yom_ease(_k) { var k = clamp(_k, 0, 1); return 1 - power(1 - k, 3); }
function yom_fmod(_a, _b) { return _a - floor(_a / _b) * _b; }

// แสงเรือง (บวกสี) รอบจุด
function yom_glow(_x, _y, _r, _col, _a) {
    gpu_set_blendmode(bm_add);
    draw_set_alpha(_a);
    draw_circle_colour(_x, _y, _r, _col, c_black, false);
    draw_set_alpha(1);
    gpu_set_blendmode(bm_normal);
}

// ---- surface ฉากครึ่งความละเอียด
function yom_art_begin() {
    if (!surface_exists(global.yom_art_surf)) global.yom_art_surf = surface_create(YOM_LW, YOM_LH);
    surface_set_target(global.yom_art_surf);
    draw_clear(global.pa_bg0);
}
function yom_art_end(_ox, _oy) {
    surface_reset_target();
    gpu_set_texfilter(false);
    draw_surface_ext(global.yom_art_surf, _ox, _oy, 2, 2, 0, c_white, 1);
}

// ---- ซุ้มโค้งแหลมแบบ gothic (equilateral arch) _d = ความสูงเหนือแนวโค้ง คืนครึ่งความกว้าง
function yom_arch_w(_r, _d) {
    if (_d <= 0) return _r;
    var q = 4 * _r * _r - _d * _d;
    return (q <= 0) ? 0 : sqrt(q) - _r;
}
function yom_arch_fill(_cx, _r, _spring, _base, _col) {
    draw_set_colour(_col);
    draw_rectangle(_cx - _r, _spring, _cx + _r, _base, false);
    var h = 1.732 * _r;
    for (var d = 0; d < h; d++) { var w = yom_arch_w(_r, d); draw_rectangle(_cx - w, _spring - d - 1, _cx + w, _spring - d, false); }
}
function yom_arch_line(_cx, _r, _spring, _base, _col, _t) {
    draw_set_colour(_col);
    draw_rectangle(_cx - _r - _t, _spring, _cx - _r - 1, _base, false);
    draw_rectangle(_cx + _r + 1, _spring, _cx + _r + _t, _base, false);
    var h = 1.732 * (_r + _t);
    for (var d = 0; d < h; d++) {
        var wo = yom_arch_w(_r + _t, d), wi = yom_arch_w(_r, d);
        draw_rectangle(_cx - wo, _spring - d - 1, _cx - wi, _spring - d, false);
        draw_rectangle(_cx + wi, _spring - d - 1, _cx + wo, _spring - d, false);
    }
}
// กระจกสีในซุ้ม: ช่องละ 8 px ส่องแสงช้าๆ
function yom_arch_glass(_cx, _r, _spring, _base, _t, _tint) {
    var top = _spring - 1.732 * _r;
    for (var yy = top; yy < _base; yy += 8) for (var xx = _cx - _r; xx < _cx + _r; xx += 8) {
        var mx = xx + 4, my = yy + 4;
        if (abs(mx - _cx) > yom_arch_w(_r, _spring - my) - 3) continue;
        var k = ((floor(xx) * 7 + floor(yy) * 13) >> 2) mod 4;
        draw_set_alpha(0.36 + 0.14 * sin(_t * 1.2 + xx * 0.21 + yy * 0.13));
        draw_set_colour(merge_colour(global.pa_glass[k], _tint, 0.35));
        draw_rectangle(xx + 1, yy + 1, xx + 6, yy + 6, false);
    }
    draw_set_alpha(1);
}

function yom_candle(_x, _y, _t) {
    draw_set_colour(global.pa_bone); draw_rectangle(_x, _y, _x + 3, _y + 11, false);
    draw_set_colour(yom_shade(global.pa_bone, -0.2)); draw_rectangle(_x + 3, _y, _x + 3, _y + 11, false);
    var f = round(sin(_t * 17 + _x) * 0.8 + random(0.6));
    yom_glow(_x + 2, _y - 3, 18, global.pa_eye, 0.22 + 0.05 * sin(_t * 9 + _x));
    draw_set_colour(make_color_rgb(255, 207, 106)); draw_rectangle(_x + 1, _y - 4 - f, _x + 2, _y - 1, false);
    draw_set_colour(make_color_rgb(255, 241, 192)); draw_rectangle(_x + 1, _y - 2, _x + 1, _y - 1, false);
}

// ---- ฉากมหาวิหาร: หน้าต่างกุหลาบหลังศัตรู หน้าต่างกระจกสี เสา เชิงเทียน พื้น _tint = สีประจำขุม (palette swap)
function yom_scene_cathedral(_t, _tint) {
    draw_set_colour(global.pa_bg1); draw_rectangle(0, 120, YOM_LW, 254, false);
    draw_set_colour(yom_shade(global.pa_bg1, -0.35)); draw_rectangle(0, 254, YOM_LW, YOM_LH, false);
    draw_set_colour(yom_shade(global.pa_bg1, -0.15));
    for (var yy = 260; yy < YOM_LH; yy += 12) draw_rectangle(0, yy, YOM_LW, yy, false);

    var wins = [46, 142, 498, 594];
    for (var i = 0; i < 4; i++) {
        var cx = wins[i];
        yom_arch_fill(cx, 22, 74, 200, make_color_rgb(20, 10, 14));
        yom_arch_glass(cx, 22, 74, 200, _t, _tint);
        yom_arch_line(cx, 22, 74, 200, global.pa_trim, 2);
        draw_set_colour(global.pa_trim); draw_rectangle(cx, 54, cx + 1, 200, false);
        var dir = (cx < 320) ? 1 : -1;
        draw_set_alpha(0.05); draw_set_colour(make_color_rgb(255, 207, 154));
        draw_triangle(cx - 18, 120, cx + 18, 120, cx + 70 * dir, 300, false);
        draw_triangle(cx - 18 * dir, 120, cx + 70 * dir, 300, cx + 20 * dir, 300, false);
        draw_set_alpha(1);
    }
    var cols = [88, 186, 440, 538];
    for (var i = 0; i < 4; i++) {
        var x1 = cols[i];
        draw_set_colour(yom_shade(global.pa_bg0, 0.07)); draw_rectangle(x1, 16, x1 + 13, 254, false);
        draw_set_colour(yom_shade(global.pa_bg0, -0.3)); draw_rectangle(x1 + 10, 16, x1 + 13, 254, false);
        draw_set_colour(global.pa_trim); draw_rectangle(x1 - 3, 16, x1 + 16, 18, false); draw_rectangle(x1 - 3, 250, x1 + 16, 253, false);
    }
    // หน้าต่างกุหลาบ
    var rx = 320, ry = 66, rr = 58;
    draw_set_colour(make_color_rgb(20, 10, 14)); draw_circle(rx, ry, rr, false);
    for (var i = 0; i < 16; i++) {
        var a0 = i / 16 * 2 * pi + _t * 0.05, a1 = a0 + 2 * pi / 16;
        draw_set_alpha(0.35 + 0.15 * sin(_t * 1.3 + i));
        draw_set_colour(merge_colour(global.pa_glass[i mod 4], _tint, 0.35));
        for (var s = 0; s < 3; s++) {
            var b0 = a0 + (a1 - a0) * s / 3, b1 = a0 + (a1 - a0) * (s + 1) / 3;
            draw_triangle(rx, ry, rx + cos(b0) * (rr - 4), ry + sin(b0) * (rr - 4), rx + cos(b1) * (rr - 4), ry + sin(b1) * (rr - 4), false);
        }
    }
    draw_set_alpha(1);
    draw_set_colour(global.pa_trim);
    for (var w = 0; w < 3; w++) draw_circle(rx, ry, rr - w, true);
    draw_circle(rx, ry, rr * 0.45, true); draw_circle(rx, ry, rr * 0.45 - 1, true);
    for (var i = 0; i < 16; i++) {
        var an = i / 16 * 2 * pi + _t * 0.05;
        draw_line(rx + cos(an) * rr * 0.45, ry + sin(an) * rr * 0.45, rx + cos(an) * rr, ry + sin(an) * rr);
    }
    // เชิงเทียน
    var cs = [22, 610];
    for (var i = 0; i < 2; i++) {
        var x1 = cs[i];
        draw_set_colour(make_color_rgb(58, 42, 34)); draw_rectangle(x1 + 3, 160, x1 + 5, 252, false); draw_rectangle(x1 - 8, 158, x1 + 16, 160, false);
        yom_candle(x1 - 8, 146, _t); yom_candle(x1 + 2, 140, _t + 1); yom_candle(x1 + 12, 146, _t + 2);
    }
}

// ---- ศัตรู (เงาพิกเซล) วาดลง surface ครึ่งความละเอียด
function yom_draw_enemy(_x0, _y0, _px, _body, _eye, _hit, _blink, _a) {
    var m = global.yom_enemy_map, n = array_length(m);
    draw_set_alpha(_a);
    for (var r = 0; r < n; r++) {
        var row = m[r], rc = yom_shade(_body, -(r / n) * 0.4);
        for (var k = 1; k <= string_length(row); k++) {
            var ch = string_char_at(row, k);
            if (ch == ".") continue;
            var col = rc;
            if (_hit) col = global.pa_white;
            else if (ch == "e") col = _blink ? _body : _eye;
            else if (ch == "h") col = yom_shade(_body, 0.18);
            else if (ch == "d") col = yom_shade(_body, -0.6);
            else if (ch == "c") col = global.pa_bone;
            draw_set_colour(col);
            var xx = _x0 + (k - 1) * _px, yy = _y0 + r * _px;
            draw_rectangle(xx, yy, xx + _px - 1, yy + _px - 1, false);
        }
    }
    draw_set_alpha(1);
    if (!_hit && !_blink && _a > 0.5) {
        yom_glow(_x0 + 8 * _px, _y0 + 6.5 * _px, 9, _eye, 0.5 * _a);
        yom_glow(_x0 + 16 * _px, _y0 + 6.5 * _px, 9, _eye, 0.5 * _a);
    }
}

// ---- ละอองเถ้าไฟ (ครึ่งความละเอียด)
function yom_parts_step(_dt) {
    if (random(1) < 0.8) array_push(global.yom_parts, { px: random(YOM_LW), py: 256, vx: 0, vy: -10 - random(14), life: 4, mx: 4, col: make_color_rgb(224, 121, 58) });
    var keep = [];
    for (var i = 0; i < array_length(global.yom_parts); i++) {
        var q = global.yom_parts[i];
        q.life -= _dt;
        q.px += (q.vx + sin(q.py * 0.15) * 4) * _dt;
        q.py += q.vy * _dt;
        q.vx *= 0.97;
        if (q.life > 0 && q.py > -2 && q.py < YOM_LH) array_push(keep, q);
    }
    global.yom_parts = keep;
}
function yom_parts_burst(_x, _y, _n, _col) {
    repeat (_n) {
        var an = random(2 * pi), sp = 20 + random(50);
        array_push(global.yom_parts, { px: _x, py: _y, vx: cos(an) * sp, vy: sin(an) * sp - 15, life: 0.9 + random(0.6), mx: 1.5, col: _col });
    }
}
function yom_parts_draw() {
    for (var i = 0; i < array_length(global.yom_parts); i++) {
        var q = global.yom_parts[i];
        draw_set_alpha(min(1, q.life / q.mx * 1.5)); draw_set_colour(q.col);
        draw_rectangle(floor(q.px), floor(q.py), floor(q.px), floor(q.py), false);
    }
    draw_set_alpha(1);
}

// ---- ขอบมืด (ความละเอียดเต็ม)
function yom_grad_quad(_x1, _y1, _x2, _y2, _atl, _atr, _abr, _abl) {
    draw_primitive_begin(pr_trianglelist);
    draw_vertex_colour(_x1, _y1, c_black, _atl); draw_vertex_colour(_x2, _y1, c_black, _atr); draw_vertex_colour(_x2, _y2, c_black, _abr);
    draw_vertex_colour(_x1, _y1, c_black, _atl); draw_vertex_colour(_x2, _y2, c_black, _abr); draw_vertex_colour(_x1, _y2, c_black, _abl);
    draw_primitive_end();
}
function yom_vignette() {
    var a = 0.55;
    yom_grad_quad(0, 0, 240, 720, a, 0, 0, a);
    yom_grad_quad(1040, 0, 1280, 720, 0, a, a, 0);
    yom_grad_quad(0, 0, 1280, 140, a * 0.8, a * 0.8, 0, 0);
    yom_grad_quad(0, 610, 1280, 720, 0, 0, a, a);
}

// ---- ภาพศัตรูจริงจากทีม (ข้อมูลใน scr_yom_sprites สร้างด้วย scripts/gen-sprites.mjs)
// สร้าง sprite ตอนใช้ครั้งแรก แยกตามขุม: ขุม 1 ใช้สีต้นฉบับ ขุมอื่นเปลี่ยนสีตามสีประจำขุม (palette swap) แล้วเก็บไว้ใช้ซ้ำ
function yom_b91(_b) { return _b - 35 - ((_b > 92) ? 1 : 0); }

// สีเทา/ดำรับสีของขุม, สีที่มีสีสันเปลี่ยนเฉดตามขุม, แดงจัด (ตา เลือด) คงไว้เป็นเอกลักษณ์
function yom_recolor(_c, _tint) {
    var th = colour_get_hue(_tint);
    var h = colour_get_hue(_c), s = colour_get_saturation(_c), v = colour_get_value(_c);
    if (s > 150 && v > 80 && (h < 14 || h > 240)) return _c;
    if (s < 60) return make_colour_hsv(th, 70 + s * 0.5, min(255, 18 + v * 0.93));
    return make_colour_hsv(th, s * 0.85, v);
}

// คืน sprite ของศัตรูชื่อ _name ในขุม _hell หรือ -1 ถ้ายังไม่มีภาพ (ใช้เงาชั่วคราวแทน) ต้องเรียกใน Draw event นอก surface อื่น
function yom_enemy_sprite(_name, _hell) {
    if (!variable_global_exists("yom_spr_data")) yom_sprite_data_init();
    if (!variable_global_exists("yom_spr_cache")) global.yom_spr_cache = {};
    var d = global.yom_spr_data[$ _name];
    if (is_undefined(d)) return -1;
    var key = _name + "#" + string(_hell);
    var spr = global.yom_spr_cache[$ key];
    if (!is_undefined(spr) && sprite_exists(spr)) return spr;
    var t = global.yom_rules.hells[_hell].tint, tint = make_color_rgb(t[0], t[1], t[2]);
    var n = array_length(d.pal), cols = array_create(n, c_white);
    for (var i = 1; i < n; i++) {
        var p = d.pal[i], c = make_color_rgb(p[0], p[1], p[2]);
        cols[i] = (_hell == 0) ? c : yom_recolor(c, tint);
    }
    cols[0] = merge_colour(make_color_rgb(128, 88, 76), tint, 0.3);   // เส้นขอบสว่างรอบตัว ให้เห็นรูปร่างบนพื้นมืด
    var surf = surface_create(d.w, d.h);
    surface_set_target(surf);
    draw_clear_alpha(c_black, 0);
    draw_set_alpha(1);
    var s = d.runs, L = string_length(s);
    for (var i = 1; i <= L; i += 4) {
        var xx = yom_b91(string_byte_at(s, i)), yy = yom_b91(string_byte_at(s, i + 1));
        draw_set_colour(cols[yom_b91(string_byte_at(s, i + 3))]);
        draw_rectangle(xx, yy, xx + yom_b91(string_byte_at(s, i + 2)) - 1, yy, false);
    }
    surface_reset_target();
    spr = sprite_create_from_surface(surf, 0, 0, d.w, d.h, false, false, 0, 0);
    surface_free(surf);
    global.yom_spr_cache[$ key] = spr;
    return spr;
}

// วาดศัตรูจาก sprite ลง surface ครึ่งความละเอียด: เท้าอยู่ที่ _foot_y กึ่งกลางที่ _cx ขนาด ×2
// _hit = แฟลชขาวตอนโดนตี, _a = ความทึบ (โผล่/ตาย)
function yom_draw_enemy_sprite(_spr, _name, _cx, _foot_y, _t, _hit, _a) {
    var d = global.yom_spr_data[$ _name], sc = 2;
    var breathe = d.fly ? 0 : 0.025 * sin(_t * 2.2);              // ตัวบนพื้นหายใจ (ยืด-หด)
    var bob = d.fly ? round(sin(_t * 3.1) * 4) : 0;                // ตัวบินลอยขึ้นลง
    var sy = sc * (1 + breathe);
    var x0 = round(_cx - (d.bx0 + d.bx1 + 1) / 2 * sc);
    var y0 = round(_foot_y - (d.by1 + 1) * sy) + bob;
    var shw = (d.bx1 - d.bx0) * sc * (d.fly ? 0.5 : 0.8);
    draw_set_alpha((d.fly ? 0.25 : 0.45) * _a); draw_set_colour(c_black);
    draw_ellipse(_cx - shw / 2, _foot_y - 4, _cx + shw / 2, _foot_y + 4, false);
    draw_set_alpha(1);
    draw_sprite_ext(_spr, 0, x0, y0, sc, sy, 0, c_white, _a);
    if (_hit) {
        gpu_set_blendmode(bm_add);
        repeat (3) draw_sprite_ext(_spr, 0, x0, y0, sc, sy, 0, c_white, _a);
        gpu_set_blendmode(bm_normal);
    }
}

// ---- ไม้เซียมซี (วาดที่ความละเอียดเต็ม เป็นขั้นละ 2 px ให้เข้ากับภาพพิกเซล)
// ทรงไม้: ปลายแหลมสูง _tip px แล้วเป็นแท่งตรงถึง _h  _g = ขยายออกทุกด้าน (ใช้วาดเส้นขอบ)
function yom_stick_shape(_x, _y, _w, _h, _tip, _g, _col) {
    draw_set_colour(_col);
    var cx = _x + _w / 2;
    for (var d = 0; d < _tip; d += 2) {
        var hw = max(2, round((d + 2) / _tip * _w / 2 / 2) * 2) + _g;
        draw_rectangle(cx - hw, _y + d - ((d == 0) ? _g : 0), cx + hw - 1, _y + d + 1, false);
    }
    draw_rectangle(_x - _g, _y + _tip, _x + _w - 1 + _g, _y + _h - 1 + _g, false);
}

// ไม้ 1 ก้าน ขนาด 52 x 140: หัวแหลมสีแดงมีเลขสีทอง สีแดงย้อยลงตัวไม้ไผ่ ด้านขวาเป็นเงา
// _oc = สีเส้นขอบ (ค้าง/ชี้/ปกติ), _held = เขียน HELD บนตัวไม้
function yom_draw_stick(_x, _y, _num, _oc, _held) {
    var w = 52, h = 140, tip = 30, head = 68, cx = _x + w / 2;
    var red = make_color_rgb(192, 56, 50), red_d = make_color_rgb(142, 34, 36), red_l = make_color_rgb(226, 102, 88);
    var wood = make_color_rgb(204, 156, 78), wood_d = make_color_rgb(150, 104, 52), wood_l = make_color_rgb(232, 194, 118);
    yom_stick_shape(_x, _y, w, h, tip, 2, _oc);
    // ตัวไม้ไผ่ + เงาขวา + แสงซ้าย + ลายเสี้ยน
    draw_set_colour(wood);   draw_rectangle(_x, _y + head - 4, _x + w - 1, _y + h - 1, false);
    draw_set_colour(wood_d); draw_rectangle(_x + w - 12, _y + head - 4, _x + w - 1, _y + h - 1, false);
    draw_rectangle(_x + 18, _y + head + 16, _x + 19, _y + h - 12, false); draw_rectangle(_x + 30, _y + head + 34, _x + 31, _y + h - 2, false);
    draw_set_colour(wood_l); draw_rectangle(_x + 4, _y + head, _x + 7, _y + h - 1, false);
    // หัวแดง + สีย้อยลงตัวไม้
    yom_stick_shape(_x, _y, w, head, tip, 0, red);
    draw_set_colour(red);
    draw_rectangle(_x + 6, _y + head, _x + 13, _y + head + 7, false);
    draw_rectangle(_x + 26, _y + head, _x + 31, _y + head + 11, false);
    draw_rectangle(_x + 38, _y + head, _x + 43, _y + head + 3, false);
    // เงาขวาของหัว (รวมปลายแหลม) + แสงซ้าย
    draw_set_colour(red_d);
    for (var d = 0; d < tip; d += 2) {
        var hw = max(2, round((d + 2) / tip * w / 2 / 2) * 2), xl = max(_x + w - 12, cx - hw), xr = cx + hw - 1;
        if (xl <= xr) draw_rectangle(xl, _y + d, xr, _y + d + 1, false);
    }
    draw_rectangle(_x + w - 12, _y + tip, _x + w - 1, _y + head - 1, false);
    draw_rectangle(_x + w - 12, _y + head, _x + w - 9, _y + head + 5, false);
    draw_set_colour(red_l); draw_rectangle(_x + 4, _y + tip, _x + 7, _y + head - 1, false);
    // เลขสีทองบนหัวแดง
    yom_txt(cx - 2, _y + 48, string(_num), make_color_rgb(255, 214, 120), 3, fa_center);
    if (_held) yom_txt(cx - 2, _y + 88, "HELD", global.pa_ink, 1, fa_center);
}

// ---- แถบเลือด: _f = เลือดที่เหลือ (0–1), _tf = ตำแหน่งเลือดก่อนโดนตี (ส่วนที่เพิ่งเสียเป็นสีขาวจางตามหลัง)
function yom_hp_bar(_x1, _y1, _x2, _y2, _f, _tf, _col) {
    var w = _x2 - _x1;
    draw_set_colour(global.c_ink); draw_rectangle(_x1, _y1, _x2, _y2, false);
    if (_tf > _f) { draw_set_alpha(0.75); draw_set_colour(global.pa_white); draw_rectangle(_x1 + w * _f, _y1, _x1 + w * _tf, _y2, false); draw_set_alpha(1); }
    if (_f > 0) {
        draw_set_colour(_col); draw_rectangle(_x1, _y1, _x1 + w * _f, _y2, false);
        draw_set_colour(yom_shade(_col, 0.25)); draw_rectangle(_x1, _y1, _x1 + w * _f, _y1 + 1, false);
    }
}

// ---- ไอคอน relic รูปโล่ ขนาด _w x _h  _has = มีของ, _plain = relic ธรรมดา (p*) ใช้สีกระดูก ส่วน NFT (n*) ใช้สีส้ม
function yom_relic_icon(_x, _y, _w, _h, _has, _plain, _sel, _t) {
    var hb = round(_h * 0.62), cx = _x + _w / 2;
    if (_has) yom_glow(cx, _y + _h * 0.4, _w * 0.6, global.pa_accent, 0.18 + 0.06 * sin(_t * 2 + _x));
    draw_set_colour(yom_shade(global.pa_panel, -0.3));
    draw_rectangle(_x, _y, _x + _w, _y + hb, false); draw_triangle(_x, _y + hb, _x + _w, _y + hb, cx, _y + _h, false);
    draw_set_colour(_sel ? global.pa_accent : (_has ? global.pa_trim : global.c_line));
    draw_line_width(_x, _y, _x + _w, _y, 2); draw_line_width(_x, _y, _x, _y + hb, 2); draw_line_width(_x + _w, _y, _x + _w, _y + hb, 2);
    draw_line_width(_x, _y + hb, cx, _y + _h, 2); draw_line_width(_x + _w, _y + hb, cx, _y + _h, 2);
    if (_has) {
        var g = max(2, round(_w * 0.14));
        draw_set_colour(_plain ? global.pa_bone : global.pa_accent); draw_rectangle(cx - g * 2, _y + hb * 0.35, cx + g * 2 - 1, _y + hb * 0.35 + g * 4 - 1, false);
        draw_set_colour(global.pa_panel); draw_rectangle(cx - g / 2, _y + hb * 0.35 + g * 1.5, cx + g / 2 - 1, _y + hb * 0.35 + g * 2.5 - 1, false);
    }
}
