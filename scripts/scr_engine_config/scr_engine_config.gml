function engine_config_defaults() {
    return {
        config_version : 1,
        video : {
            width         : 1280,
            height        : 720,
            render_width  : 1280,
            render_height : 720,
            fullscreen    : false,
            vsync         : true,
            antialiasing  : 0
        },
        audio : { master : 1.0, music : 0.8, sfx : 1.0 },
        game  : {
            mode               : "traditional",
            language           : "es",
            training_framedata : true
        },
        debug : { overlay : false }
    };
}

function cfg_num(_v, _def, _min, _max)  { return is_real(_v) ? clamp(_v, _min, _max) : _def; }
function cfg_bool(_v, _def)             { return is_bool(_v) ? _v : _def; }
function cfg_enum(_v, _def, _allowed)   { return array_contains(_allowed, _v) ? _v : _def; }

function engine_config_sanitize(_c) {
    var _d = engine_config_defaults();
    var _v = _c.video, _dv = _d.video;
    _v.width         = floor(cfg_num(_v.width,         _dv.width,         320, 7680));
    _v.height        = floor(cfg_num(_v.height,        _dv.height,        240, 4320));
    _v.render_width  = floor(cfg_num(_v.render_width,  _dv.render_width,  320, 7680));
    _v.render_height = floor(cfg_num(_v.render_height, _dv.render_height, 240, 4320));
    _v.fullscreen    = cfg_bool(_v.fullscreen, _dv.fullscreen);
    _v.vsync         = cfg_bool(_v.vsync,      _dv.vsync);
    _v.antialiasing  = cfg_enum(_v.antialiasing, 0, [0, 2, 4, 8]);

    var _a = _c.audio, _da = _d.audio;
    _a.master = cfg_num(_a.master, _da.master, 0, 1);
    _a.music  = cfg_num(_a.music,  _da.music,  0, 1);
    _a.sfx    = cfg_num(_a.sfx,    _da.sfx,    0, 1);

    var _g = _c.game, _dg = _d.game;
    _g.mode               = cfg_enum(_g.mode, _dg.mode, ["traditional", "platform"]);
    _g.language           = is_string(_g.language) ? _g.language : _dg.language;
    _g.training_framedata = cfg_bool(_g.training_framedata, _dg.training_framedata);

    _c.debug.overlay = cfg_bool(_c.debug.overlay, false);
    return _c;
}

function engine_config_load() {
    var _path = engine_path(FILE_CONFIG);
    var _cfg  = json_load_or_create(_path, engine_config_defaults());
    var _before = json_stringify(_cfg);
    engine_config_sanitize(_cfg);
    if (json_stringify(_cfg) != _before) json_write_file(_path, _cfg);
    return _cfg;
}

function engine_config_save(_cfg) {
    return json_write_file(engine_path(FILE_CONFIG), _cfg);
}

function engine_config_apply(_cfg) {
    var _v = _cfg.video;
    display_reset(_v.antialiasing, _v.vsync);
    window_set_fullscreen(_v.fullscreen);
    if (!_v.fullscreen) {
        window_set_size(_v.width, _v.height);
        window_center();
    }
    surface_resize(application_surface, _v.render_width, _v.render_height);
    display_set_gui_size(_v.render_width, _v.render_height);
    audio_master_gain(_cfg.audio.master);
}