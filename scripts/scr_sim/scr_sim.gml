function stage_bounds(_stage, _rw, _rh) {
    var _b = { left : 0, right : _rw, ground : _rh - 100 };
    if (!is_undefined(_stage)) {
        var _m = _stage.manifest[$ "bounds"];
        if (is_struct(_m)) {
            if (is_real(_m[$ "left"]))   _b.left   = _m.left;
            if (is_real(_m[$ "right"]))  _b.right  = _m.right;
            if (is_real(_m[$ "ground"])) _b.ground = _m.ground;
        }
    }
    if (_b.right - _b.left < 200) {
        _b.left = 0;
        _b.right = _rw;
    }
    return _b;
}

function sim_create_player(_entry, _phys, _x, _facing, _ground) {
    return {
        id             : _entry.id,
        x              : _x,
        y              : _ground,
        vx             : 0,
        vy             : 0,
        facing         : _facing,
        on_ground      : true,
        fast_fall      : false,
        air_jumps_left : _phys.air_jumps,
        life           : _entry.stats.life,
        life_max       : _entry.stats.life,
        damage_pct     : 0,
        state          : "idle",
        hitstun_timer  : 0,
        attack_has_hit : false,
        in_prev        : 0,
        phys           : _phys,
        w              : _entry.body.width,
        h_stand        : _entry.body.height,
        h_crouch       : _entry.body.crouch_height,
        h              : _entry.body.height,
        anim_pack      : _entry.anim,
        anim_name      : "idle",
        anim_frame     : 0,
        anim_timer     : 0,
        anim_done      : false
    };
}

function sim_create(_char_a, _char_b, _stage, _mode, _physics, _rw, _rh) {
    var _bounds = stage_bounds(_stage, _rw, _rh);
    var _span = _bounds.right - _bounds.left;
    var _pa = char_resolve_physics(_char_a, _physics, _mode);
    var _pb = char_resolve_physics(_char_b, _physics, _mode);
    var _p1 = sim_create_player(_char_a, _pa, _bounds.left + _span * 0.35, 1, _bounds.ground);
    var _p2 = sim_create_player(_char_b, _pb, _bounds.left + _span * 0.65, -1, _bounds.ground);
    return {
        frame   : 0,
        mode    : _mode,
        bounds  : _bounds,
        players : [_p1, _p2]
    };
}

function sim_approach(_v, _target, _step) {
    if (_v < _target) return min(_v + _step, _target);
    return max(_v - _step, _target);
}

function sim_start_attack(_p, _atk_state) {
    _p.state = _atk_state;
    _p.attack_has_hit = false;
    if (_p.on_ground) _p.vx = 0;
    sim_anim_set(_p, _atk_state);
}

function sim_move_traditional(_p, _o, _dir, _down, _jump, _atk_a) {
    var _ph = _p.phys;
    if (!_p.on_ground) return;

    if (_o.x > _p.x) _p.facing = 1;
    else if (_o.x < _p.x) _p.facing = -1;

    if (_atk_a) {
        sim_start_attack(_p, "attack_a");
        return;
    }

    if (_down) {
        _p.state = "crouch";
        _p.h = _p.h_crouch;
        _p.vx = 0;
        return;
    }

    _p.h = _p.h_stand;

    if (_jump) {
        _p.vy = -_ph.jump_speed;
        _p.on_ground = false;
        if (_dir == _p.facing) _p.vx = _p.facing * _ph.jump_fwd;
        else if (_dir == -_p.facing) _p.vx = -_p.facing * _ph.jump_back;
        else _p.vx = 0;
        _p.state = "jump";
    } else if (_dir == 0) {
        _p.vx = 0;
        _p.state = "idle";
    } else {
        var _fwd = (_dir == _p.facing);
        _p.vx = _dir * (_fwd ? _ph.walk_fwd : _ph.walk_back);
        _p.state = _fwd ? "walk_fwd" : "walk_back";
    }
}

function sim_move_platform(_p, _dir, _down, _jump, _atk_a) {
    var _ph = _p.phys;
    if (_dir != 0) _p.facing = _dir;

    if (_atk_a) {
        sim_start_attack(_p, "attack_a");
        return;
    }

    if (_p.on_ground) {
        _p.air_jumps_left = _ph.air_jumps;
        _p.h = _down ? _p.h_crouch : _p.h_stand;
        if (_down) {
            _p.vx *= _ph.ground_friction;
            _p.state = "crouch";
        } else if (_dir != 0) {
            _p.vx = _dir * _ph.run_speed;
            _p.state = "run";
        } else {
            _p.vx *= _ph.ground_friction;
            if (abs(_p.vx) < 0.1) _p.vx = 0;
            _p.state = "idle";
        }
        if (_jump) {
            _p.vy = -_ph.jump_speed;
            _p.on_ground = false;
            _p.state = "jump";
        }
    } else {
        _p.h = _p.h_stand;
        if (_dir != 0) _p.vx = sim_approach(_p.vx, _dir * _ph.air_speed, 0.35);
        else _p.vx *= _ph.air_friction;

        if (_jump && _p.air_jumps_left > 0) {
            _p.vy = -_ph.jump_speed;
            _p.air_jumps_left--;
            _p.fast_fall = false;
        }
        if (_down && _p.vy > 0) {
            _p.fast_fall = true;
            _p.vy = _ph[$ "fast_fall_speed"] ?? _ph.max_fall_speed;
        }
        _p.state = (_p.vy < 0) ? "jump" : "fall";
    }
}

function sim_integrate(_sim, _p) {
    var _b = _sim.bounds;
    var _ph = _p.phys;
    var _cap = _p.fast_fall ? (_ph[$ "fast_fall_speed"] ?? _ph.max_fall_speed) : _ph.max_fall_speed;

    if (!_p.on_ground) _p.vy = min(_p.vy + _ph.gravity, _cap);

    _p.x += _p.vx;
    _p.y += _p.vy;

    var _hw = _p.w * 0.5;
    _p.x = clamp(_p.x, _b.left + _hw, _b.right - _hw);

    if (_p.y >= _b.ground) {
        _p.y = _b.ground;
        _p.vy = 0;
        if (!_p.on_ground) {
            _p.on_ground = true;
            _p.fast_fall = false;
            if (_p.state == "jump" || _p.state == "fall") _p.state = "idle";
            if (_sim.mode != "platform") _p.vx = 0;
        }
    }
}

function sim_resolve_pushbox(_sim) {
    if (_sim.mode == "platform") return;
    var _a = _sim.players[0];
    var _b = _sim.players[1];

    var _overlap_x = (_a.w + _b.w) * 0.5 - abs(_a.x - _b.x);
    var _overlap_y = (_a.y > _b.y - _b.h) && (_b.y > _a.y - _a.h);
    if (_overlap_x <= 0 || !_overlap_y) return;

    var _bd = _sim.bounds;
    var _min_a = _bd.left + _a.w * 0.5;
    var _max_a = _bd.right - _a.w * 0.5;
    var _min_b = _bd.left + _b.w * 0.5;
    var _max_b = _bd.right - _b.w * 0.5;

    if (_a.on_ground && _b.on_ground) {
        var _d = 0;
        if (_a.x < _b.x) _d = -1;
        else if (_a.x > _b.x) _d = 1;
        else _d = -_a.facing;

        var _step = min(_overlap_x, 12.0);
        var _push_a = _d * _step * 0.5;
        var _push_b = -_d * _step * 0.5;

        // Corner push determinista: si uno pega contra la pared, el otro absorbe el resto
        var _next_a = _a.x + _push_a;
        var _next_b = _b.x + _push_b;
        if (_next_a < _min_a) {
            _push_b += (_min_a - _next_a);
            _next_a = _min_a;
        } else if (_next_a > _max_a) {
            _push_b -= (_next_a - _max_a);
            _next_a = _max_a;
        }
        if (_next_b < _min_b) {
            _push_a += (_min_b - _next_b);
            _next_b = _min_b;
        } else if (_next_b > _max_b) {
            _push_a -= (_next_b - _max_b);
            _next_b = _max_b;
        }

        _a.x = clamp(_a.x + _push_a, _min_a, _max_a);
        _b.x = clamp(_b.x + _push_b, _min_b, _max_b);
    } else {
        // Deslizamiento progresivo estilo M.U.G.E.N / Ikemen GO al caer sobre el oponente
        var _air = !_a.on_ground ? _a : _b;
        var _gnd = !_a.on_ground ? _b : _a;

        if (_air.vy >= 0) {
            var _side = 0;
            if (_air.x < _gnd.x) _side = -1;
            else if (_air.x > _gnd.x) _side = 1;
            else if (_air.vx != 0) _side = sign(_air.vx);
            else _side = -_air.facing;

            // Deslizamiento suave por frame (sin teletransporte) y reparto con el jugador en tierra
            var _slide = min(_overlap_x, 6.5);
            var _gnd_ratio = (_air.y > _gnd.y - _gnd.h * 0.65) ? 0.35 : 0.0;

            var _move_air = _side * _slide * (1.0 - _gnd_ratio);
            var _move_gnd = -_side * _slide * _gnd_ratio;

            // Si el jugador en tierra está contra la esquina, el aéreo desliza el 100%
            var _gnd_min = (_gnd == _a) ? _min_a : _min_b;
            var _gnd_max = (_gnd == _a) ? _max_a : _max_b;
            if ((_gnd.x + _move_gnd < _gnd_min) || (_gnd.x + _move_gnd > _gnd_max)) {
                _move_air = _side * _slide;
                _move_gnd = 0;
            }

            _air.x += _move_air;
            _gnd.x += _move_gnd;

            _a.x = clamp(_a.x, _min_a, _max_a);
            _b.x = clamp(_b.x, _min_b, _max_b);
        }
    }
}

function sim_box_world(_p, _bx) {
    var _sc = (!is_undefined(_p.anim_pack)) ? _p.anim_pack.scale : 1.0;
    var _x1 = _p.x + _bx.x1 * _sc * _p.facing;
    var _x2 = _p.x + _bx.x2 * _sc * _p.facing;
    var _y1 = _p.y + _bx.y1 * _sc;
    var _y2 = _p.y + _bx.y2 * _sc;
    return {
        x1 : min(_x1, _x2),
        y1 : min(_y1, _y2),
        x2 : max(_x1, _x2),
        y2 : max(_y1, _y2)
    };
}

function sim_boxes_overlap(_a, _b) {
    return (_a.x1 < _b.x2) && (_a.x2 > _b.x1) && (_a.y1 < _b.y2) && (_a.y2 > _b.y1);
}

function sim_resolve_hits(_sim) {
    var _n = array_length(_sim.players);
    for (var i = 0; i < _n; i++) {
        var _atk = _sim.players[i];
        var _def = _sim.players[(i + 1) mod _n];
        if (_atk.attack_has_hit) continue;

        var _af = sim_anim_current_frame(_atk);
        var _df = sim_anim_current_frame(_def);
        if (is_undefined(_af) || is_undefined(_df)) continue;

        var _hbs = _af.frame_data.hitboxes;
        var _hurts = _df.frame_data.hurtboxes;
        if (array_length(_hbs) == 0 || array_length(_hurts) == 0) continue;

        var _hit_data = undefined;
        for (var h = 0; h < array_length(_hbs); h++) {
            var _wb_atk = sim_box_world(_atk, _hbs[h]);
            for (var u = 0; u < array_length(_hurts); u++) {
                var _wb_def = sim_box_world(_def, _hurts[u]);
                if (sim_boxes_overlap(_wb_atk, _wb_def)) {
                    _hit_data = _hbs[h];
                    break;
                }
            }
            if (!is_undefined(_hit_data)) break;
        }

        if (!is_undefined(_hit_data)) {
            _atk.attack_has_hit = true;
            var _dmg = _hit_data[$ "damage"] ?? 50;
            var _stun = _hit_data[$ "hitstun"] ?? 12;
            var _push = _hit_data[$ "pushback"] ?? 5.0;

            if (_sim.mode == "traditional") {
                _def.life = max(0, _def.life - _dmg);
                _def.vx = _atk.facing * _push;
            } else {
                _def.damage_pct += round(_dmg * 0.1);
                var _kbx = (_hit_data[$ "knockback_x"] ?? 4.0) * (1 + _def.damage_pct * 0.015);
                var _kby = (_hit_data[$ "knockback_y"] ?? -4.0) * (1 + _def.damage_pct * 0.015);
                _def.vx = _atk.facing * _kbx;
                _def.vy = _kby;
                _def.on_ground = false;
            }
            _def.state = "hitstun";
            _def.hitstun_timer = _stun;
        }
    }
}

function sim_player_step(_sim, _p, _o, _in) {
    var _l = ((_in & INPUT_LEFT) != 0) ? 1 : 0;
    var _r = ((_in & INPUT_RIGHT) != 0) ? 1 : 0;
    var _dir = _r - _l;
    var _down = (_in & INPUT_DOWN) != 0;
    var _jump = ((_in & INPUT_UP) != 0) && ((_p.in_prev & INPUT_UP) == 0);
    var _atk_a = ((_in & INPUT_A) != 0) && ((_p.in_prev & INPUT_A) == 0);

    if (_p.state == "hitstun") {
        _p.hitstun_timer--;
        _p.vx *= 0.82;
        if (_p.hitstun_timer <= 0) {
            _p.vx = 0;
            _p.state = _p.on_ground ? "idle" : "fall";
        }
    } else if (_p.state == "attack_a") {
        if (_p.anim_done) {
            _p.state = _p.on_ground ? "idle" : "fall";
        }
    } else {
        if (_sim.mode == "platform") sim_move_platform(_p, _dir, _down, _jump, _atk_a);
        else sim_move_traditional(_p, _o, _dir, _down, _jump, _atk_a);
    }

    sim_integrate(_sim, _p);
    sim_anim_set(_p, _p.state);
    sim_anim_step(_p);
    _p.in_prev = _in;
}

function sim_step(_sim, _inputs) {
    var _n = array_length(_sim.players);
    for (var i = 0; i < _n; i++) {
        sim_player_step(_sim, _sim.players[i], _sim.players[(i + 1) mod _n], _inputs[i]);
    }
    sim_resolve_hits(_sim);
    sim_resolve_pushbox(_sim);
    _sim.frame++;
}

function battle_start(_ctrl) {
    var _ss = _ctrl.select_state;
    var _c1 = _ctrl.content.chars[_ss.p1];
    var _c2 = _ctrl.content.chars[_ss.p2];
    var _stage = undefined;
    if (array_length(_ctrl.content.stages) > 0) _stage = _ctrl.content.stages[_ss.stage];
    var _v = _ctrl.config.video;
    _ctrl.battle = {
        sim : sim_create(_c1, _c2, _stage, _ctrl.config.game.mode, _ctrl.physics, _v.render_width, _v.render_height),
        stage_name : is_undefined(_stage) ? "(sin escenario)" : _stage.name
    };
}