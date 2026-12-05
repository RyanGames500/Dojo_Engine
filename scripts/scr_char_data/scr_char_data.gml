function ddef_defaults() {
    return {
        format_version : 1,
        info : {
            id         : "unknown",
            name       : "Unnamed",
            order      : 9999,
            author     : "?",
            version    : "1.0",
            game_modes : ["traditional"]
        },
        stats : {
            life    : 1000,
            power   : 3000,
            defense : 100,
            weight  : 100
        },
        body : {
            width         : 72,
            height        : 160,
            crouch_height : 110
        },
        movement : {
            gravity    : 0.9,
            walk_fwd   : 4.2,
            walk_back  : 3.4,
            run_fwd    : 7.8,
            jump_speed : 19.5,
            jump_fwd   : 5.4,
            jump_back  : 4.8,
            air_jumps  : 0
        },
        platform : {
            run_speed       : 6.5,
            air_speed       : 4.8,
            jump_speed      : 15.0,
            short_hop_speed : 10.0,
            air_jumps       : 1
        }
    };
}

function ddef_sanitize(_m, _who, _errors) {
    var _s = _m.stats;
    _s.life    = cfg_num(_s[$ "life"],    1000, 1, 99999);
    _s.power   = cfg_num(_s[$ "power"],   3000, 0, 99999);
    _s.defense = cfg_num(_s[$ "defense"], 100,  1, 1000);
    _s.weight  = cfg_num(_s[$ "weight"],  100,  20, 500);

    var _b = _m.body;
    _b.width         = cfg_num(_b[$ "width"],         72,  10, 400);
    _b.height        = cfg_num(_b[$ "height"],        160, 20, 600);
    _b.crouch_height = cfg_num(_b[$ "crouch_height"], 110, 10, _b.height);

    var _mv = _m.movement;
    _mv.gravity    = cfg_num(_mv[$ "gravity"],    0.9,  0.05, 5.0);
    _mv.walk_fwd   = cfg_num(_mv[$ "walk_fwd"],   4.2,  0.1,  30);
    _mv.walk_back  = cfg_num(_mv[$ "walk_back"],  3.4,  0.1,  30);
    _mv.run_fwd    = cfg_num(_mv[$ "run_fwd"],    7.8,  0.1,  40);
    _mv.jump_speed = cfg_num(_mv[$ "jump_speed"], 19.5, 1.0,  50);
    _mv.jump_fwd   = cfg_num(_mv[$ "jump_fwd"],   5.4,  0,    30);
    _mv.jump_back  = cfg_num(_mv[$ "jump_back"],  4.8,  0,    30);
    _mv.air_jumps  = floor(cfg_num(_mv[$ "air_jumps"], 0, 0, 5));

    var _pl = _m.platform;
    _pl.run_speed       = cfg_num(_pl[$ "run_speed"],       6.5,  0.1, 40);
    _pl.air_speed       = cfg_num(_pl[$ "air_speed"],       4.8,  0.1, 40);
    _pl.jump_speed      = cfg_num(_pl[$ "jump_speed"],      15.0, 1.0, 50);
    _pl.short_hop_speed = cfg_num(_pl[$ "short_hop_speed"], 10.0, 1.0, _pl.jump_speed);
    _pl.air_jumps       = floor(cfg_num(_pl[$ "air_jumps"], 1, 0, 5));
}

function char_supports_mode(_entry, _mode) {
    var _gm = _entry.game_modes;
    for (var i = 0; i < array_length(_gm); i++) if (_gm[i] == _mode) return true;
    return false;
}

function char_resolve_physics(_entry, _physics, _mode) {
    var _base = (_mode == "platform") ? _physics.platform : _physics.traditional;
    var _over = (_mode == "platform") ? _entry.manifest.platform : _entry.manifest.movement;
    var _out = {};
    struct_fill_defaults(_out, _over);
    struct_fill_defaults(_out, _base);
    if (_mode == "platform") {
        var _w = _entry.stats.weight / 100;
        _out.gravity = _base.gravity * lerp(1.0, _w, 0.5);
        _out.max_fall_speed = _base.max_fall_speed * lerp(1.0, _w, 0.35);
    }
    return _out;
}