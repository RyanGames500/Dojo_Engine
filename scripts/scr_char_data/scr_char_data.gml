function ddef_defaults() {
    return {
        stats : { life : 1000, power : 3000, defense : 100, weight : 100 },
        body : { width : 40, height : 100, crouch_height : 60 },
        movement : {
            walk_fwd : 2.4, walk_back : 2.0, run_fwd : 4.6,
            jump_speed : 9.5, jump_fwd : 2.5, jump_back : 2.5, air_jumps : 0
        },
        platform : {
            run_speed : 4.0, air_speed : 3.0,
            jump_speed : 10.0, short_hop_speed : 6.0, air_jumps : 1
        }
    };
}

function ddef_ranges() {
    return [
        ["stats", "life", 1, 100000],
        ["stats", "power", 0, 100000],
        ["stats", "defense", 1, 1000],
        ["stats", "weight", 1, 1000],
        ["body", "width", 8, 512],
        ["body", "height", 8, 1024],
        ["body", "crouch_height", 8, 1024],
        ["movement", "walk_fwd", 0, 30],
        ["movement", "walk_back", 0, 30],
        ["movement", "run_fwd", 0, 40],
        ["movement", "jump_speed", 0, 60],
        ["movement", "jump_fwd", 0, 30],
        ["movement", "jump_back", 0, 30],
        ["movement", "air_jumps", 0, 10],
        ["platform", "run_speed", 0, 40],
        ["platform", "air_speed", 0, 30],
        ["platform", "jump_speed", 0, 60],
        ["platform", "short_hop_speed", 0, 60],
        ["platform", "air_jumps", 0, 10]
    ];
}

function ddef_sanitize(_d, _label, _errors) {
    var _defs = ddef_defaults();
    var _rules = ddef_ranges();
    for (var i = 0; i < array_length(_rules); i++) {
        var _r = _rules[i];
        var _sec = _d[$ _r[0]];
        var _old = _sec[$ _r[1]];
        var _def = _defs[$ _r[0]][$ _r[1]];
        var _new = cfg_num(_old, _def, _r[2], _r[3]);
        if (!is_real(_old) || _new != _old) {
            _sec[$ _r[1]] = _new;
            array_push(_errors, _label + ": " + _r[0] + "." + _r[1] + " inválido o fuera de rango, corregido a " + string(_new));
        }
    }

    var _opt  = ["gravity", "max_fall_speed", "fast_fall_speed", "ground_friction", "air_friction"];
    var _secs = ["movement", "platform"];
    for (var s = 0; s < array_length(_secs); s++) {
        var _section = _d[$ _secs[s]];
        for (var k = 0; k < array_length(_opt); k++) {
            if (variable_struct_exists(_section, _opt[k]) && !is_real(_section[$ _opt[k]])) {
                variable_struct_remove(_section, _opt[k]);
                array_push(_errors, _label + ": " + _secs[s] + "." + _opt[k] + " inválido, se usará el valor del motor");
            }
        }
    }
}

function physics_defaults() {
    return {
        physics_version : 1,
        traditional : {
            gravity : 0.5, max_fall_speed : 20.0,
            ground_friction : 0.85, air_friction : 1.0
        },
        platform : {
            gravity : 0.55, max_fall_speed : 14.0, fast_fall_speed : 20.0,
            ground_friction : 0.8, air_friction : 0.98, drop_through_frames : 6
        }
    };
}

function struct_shallow_copy(_s) {
    var _o = {};
    var _names = variable_struct_get_names(_s);
    for (var i = 0; i < array_length(_names); i++) _o[$ _names[i]] = _s[$ _names[i]];
    return _o;
}

function char_resolve_physics(_entry, _phys, _mode) {
    var _r = struct_shallow_copy(_phys[$ _mode]);
    var _src = (_mode == "platform") ? _entry.manifest.platform : _entry.manifest.movement;
    var _names = variable_struct_get_names(_src);
    for (var i = 0; i < array_length(_names); i++) _r[$ _names[i]] = _src[$ _names[i]];
    return _r;
}