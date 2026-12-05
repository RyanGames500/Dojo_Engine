function cfg_num(_val, _def, _min, _max) {
    if (!is_real(_val) && !is_int64(_val)) return _def;
    return clamp(_val, _min, _max);
}

function cfg_bool(_val, _def) {
    if (is_bool(_val)) return _val;
    if (is_real(_val)) return (_val != 0);
    return _def;
}

function engine_config_defaults() {
    return {
        format_version : 1,
        video : {
            render_width  : 1280,
            render_height : 720,
            window_scale  : 1,
            fullscreen    : false,
            vsync         : true
        },
        audio : {
            master : 1.0,
            music  : 0.8,
            sfx    : 1.0
        },
        game : {
            mode           : "traditional",
            round_time     : 99,
            rounds_to_win  : 2,
            input_delay    : 0,
            rollback_max   : 7
        },
        debug : {
            overlay : true,
            log     : true
        }
    };
}

function engine_config_sanitize(_c) {
    var _v = _c.video;
    _v.render_width  = cfg_num(_v[$ "render_width"],  1280, 320, 3840);
    _v.render_height = cfg_num(_v[$ "render_height"], 720,  240, 2160);
    _v.window_scale  = cfg_num(_v[$ "window_scale"],  1,    0.5, 4);
    _v.fullscreen    = cfg_bool(_v[$ "fullscreen"],   false);
    _v.vsync         = cfg_bool(_v[$ "vsync"],        true);

    var _a = _c.audio;
    _a.master = cfg_num(_a[$ "master"], 1.0, 0, 1);
    _a.music  = cfg_num(_a[$ "music"],  0.8, 0, 1);
    _a.sfx    = cfg_num(_a[$ "sfx"],    1.0, 0, 1);

    var _g = _c.game;
    _g.mode          = (_g[$ "mode"] == "platform") ? "platform" : "traditional";
    _g.round_time    = cfg_num(_g[$ "round_time"],    99, 10, 999);
    _g.rounds_to_win = cfg_num(_g[$ "rounds_to_win"], 2,  1,  5);
    _g.input_delay   = cfg_num(_g[$ "input_delay"],   0,  0,  8);
    _g.rollback_max  = cfg_num(_g[$ "rollback_max"],  7,  0,  12);

    var _d = _c.debug;
    _d.overlay = cfg_bool(_d[$ "overlay"], true);
    _d.log     = cfg_bool(_d[$ "log"],     true);
}

function engine_config_load() {
    var _path = engine_path(FILE_CONFIG);
    var _cfg = json_load_or_create(_path, engine_config_defaults());
    engine_config_sanitize(_cfg);
    return _cfg;
}

function engine_config_save(_cfg) {
    json_write_file(engine_path(FILE_CONFIG), _cfg);
}

function engine_config_apply(_cfg) {
    var _v = _cfg.video;
    display_set_gui_size(_v.render_width, _v.render_height);
    if (!window_get_fullscreen()) {
        window_set_size(round(_v.render_width * _v.window_scale), round(_v.render_height * _v.window_scale));
    }
    window_set_fullscreen(_v.fullscreen);
    display_reset(0, _v.vsync);
    audio_master_gain(_cfg.audio.master);
}

function physics_defaults() {
    return {
        format_version : 1,
        traditional : {
            gravity        : 0.9,
            max_fall_speed : 24.0,
            walk_fwd       : 4.2,
            walk_back      : 3.4,
            jump_speed     : 19.5,
            jump_fwd       : 5.4,
            jump_back      : 4.8,
            air_jumps      : 0
        },
        platform : {
            gravity         : 0.75,
            max_fall_speed  : 16.0,
            fast_fall_speed : 24.0,
            run_speed       : 6.5,
            air_speed       : 4.8,
            ground_friction : 0.80,
            air_friction    : 0.94,
            jump_speed      : 15.0,
            short_hop_speed : 10.0,
            air_jumps       : 1
        }
    };
}