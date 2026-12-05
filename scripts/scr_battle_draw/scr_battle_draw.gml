function battle_draw_boxes(_p, _boxes, _col, _sc) {
    draw_set_color(_col);
    for (var i = 0; i < array_length(_boxes); i++) {
        var _bx = _boxes[i];
        var _x1 = _p.x + _bx.x1 * _sc * _p.facing;
        var _x2 = _p.x + _bx.x2 * _sc * _p.facing;
        var _y1 = _p.y + _bx.y1 * _sc;
        var _y2 = _p.y + _bx.y2 * _sc;
        draw_rectangle(min(_x1, _x2), min(_y1, _y2), max(_x1, _x2), max(_y1, _y2), true);
    }
}

function battle_draw(_ctrl) {
    var _sim = _ctrl.battle.sim;
    var _b = _sim.bounds;
    var _w = display_get_gui_width();
    var _h = display_get_gui_height();

    draw_set_color(c_dkgray);
    draw_rectangle(_b.left, _b.ground, _b.right, _h, false);
    draw_set_color(c_white);
    draw_line(_b.left, _b.ground, _b.right, _b.ground);

    var _cols = [c_aqua, c_red];
    for (var i = 0; i < array_length(_sim.players); i++) {
        var _p = _sim.players[i];
        var _cur = sim_anim_current_frame(_p);
        var _drew_sprite = false;
        var _sc = (!is_undefined(_p.anim_pack)) ? _p.anim_pack.scale : 1.0;

        if (!is_undefined(_cur)) {
            var _spr_info = _p.anim_pack.sprites[$ _cur.sprite_key];
            if (is_struct(_spr_info) && sprite_exists(_spr_info.asset)) {
                var _tint = (_p.state == "hitstun") ? c_red : c_white;
                draw_sprite_ext(_spr_info.asset, _cur.frame_data.image, _p.x, _p.y, _p.facing * _sc, _sc, 0, _tint, 1);
                _drew_sprite = true;
            }
            if (_ctrl.debug_overlay) {
                battle_draw_boxes(_p, _cur.frame_data.hurtboxes, c_lime, _sc);
                battle_draw_boxes(_p, _cur.frame_data.hitboxes, c_red, _sc);
            }
        }

        if (!_drew_sprite) {
            draw_set_color(_cols[i]);
            draw_rectangle(_p.x - _p.w * 0.5, _p.y - _p.h, _p.x + _p.w * 0.5, _p.y, false);
            draw_set_color(c_white);
            var _ey = _p.y - _p.h * 0.8;
            draw_line_width(_p.x, _ey, _p.x + _p.facing * (_p.w * 0.5 + 8), _ey, 3);
        } else if (_ctrl.debug_overlay) {
            draw_set_color(c_yellow);
            draw_rectangle(_p.x - _p.w * 0.5, _p.y - _p.h, _p.x + _p.w * 0.5, _p.y, true);
        }
    }

    var _bw = 420;
    var _bh = 22;
    var _by = 24;
    for (var k = 0; k < array_length(_sim.players); k++) {
        var _q = _sim.players[k];
        var _x0 = (k == 0) ? 40 : _w - 40 - _bw;
        draw_set_color(c_white);
        draw_rectangle(_x0, _by, _x0 + _bw, _by + _bh, true);
        if (_sim.mode == "traditional") {
            var _f = clamp(_q.life / _q.life_max, 0, 1);
            draw_set_color(c_yellow);
            if (k == 0) draw_rectangle(_x0, _by, _x0 + _bw * _f, _by + _bh, false);
            else draw_rectangle(_x0 + _bw * (1 - _f), _by, _x0 + _bw, _by + _bh, false);
        } else {
            draw_set_color(c_white);
            draw_text(_x0 + 8, _by + 2, string(_q.damage_pct) + "%");
        }
    }

    draw_set_color(c_white);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    var _p1 = _sim.players[0];
    var _p2 = _sim.players[1];
    draw_text(16, 60, "Modo: " + _sim.mode + "  |  Escenario: " + _ctrl.battle.stage_name + "  |  frame: " + string(_sim.frame));
    draw_text(16, 84, "P1 " + _p1.id + " [" + _p1.state + "] life:" + string(_p1.life) + " vx:" + string_format(_p1.vx, 1, 2));
    draw_text(16, 108, "P2 " + _p2.id + " [" + _p2.state + "] life:" + string(_p2.life) + " vx:" + string_format(_p2.vx, 1, 2));
    draw_text(16, _h - 30, "P1: A D W S + Z(Golpe) | P2: flechas | F1: Cajas | R: reiniciar | F2: modo | Esc: volver");
}