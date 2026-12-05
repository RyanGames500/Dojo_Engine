function anim_load_for_char(_entry, _errors) {
    var _anim_path = manifest_find(_entry.path, _entry.folder, ".danim", "anim.json");
    var _pack = {
        scale : 1.0,
        sprites : {},
        animations : {},
        loaded : false
    };
    if (_anim_path == "") return _pack;

    var _raw = json_read_file(_anim_path);
    if (!is_struct(_raw)) {
        array_push(_errors, "char '" + _entry.id + "': .danim inválido");
        return _pack;
    }

    _pack.scale = cfg_num(_raw[$ "scale"], 1.0, 0.1, 20.0);

    var _spr_defs = _raw[$ "sprites"];
    if (is_struct(_spr_defs)) {
        var _snames = variable_struct_get_names(_spr_defs);
        for (var i = 0; i < array_length(_snames); i++) {
            var _key = _snames[i];
            var _sd = _spr_defs[$ _key];
            if (!is_struct(_sd)) continue;

            var _rel = string(_sd[$ "file"] ?? "");
            var _full = _entry.path + _rel;
            var _frames = max(1, floor(cfg_num(_sd[$ "frames"], 1, 1, 256)));

            if (file_exists(_full)) {
                var _spr = sprite_add(_full, _frames, false, false, 0, 0);
                if (_spr >= 0) {
                    var _auto_ox = floor(sprite_get_width(_spr) * 0.5);
                    var _auto_oy = sprite_get_height(_spr);
                    var _ox = is_real(_sd[$ "origin_x"]) && _sd.origin_x >= 0 ? floor(_sd.origin_x) : _auto_ox;
                    var _oy = is_real(_sd[$ "origin_y"]) && _sd.origin_y >= 0 ? floor(_sd.origin_y) : _auto_oy;
                    sprite_set_offset(_spr, _ox, _oy);

                    _pack.sprites[$ _key] = {
                        asset : _spr,
                        frames : _frames,
                        origin_x : _ox,
                        origin_y : _oy
                    };
                } else {
                    array_push(_errors, "char '" + _entry.id + "': no se pudo cargar sprite " + _rel);
                }
            } else {
                array_push(_errors, "char '" + _entry.id + "': falta sprite " + _rel);
            }
        }
    }

    var _anim_defs = _raw[$ "animations"];
    if (is_struct(_anim_defs)) {
        var _anames = variable_struct_get_names(_anim_defs);
        for (var j = 0; j < array_length(_anames); j++) {
            var _akey = _anames[j];
            var _ad = _anim_defs[$ _akey];
            if (!is_struct(_ad)) continue;

            var _flist = _ad[$ "frames"];
            if (!is_array(_flist) || array_length(_flist) == 0) continue;

            var _clean_frames = [];
            for (var k = 0; k < array_length(_flist); k++) {
                var _f = _flist[k];
                if (!is_struct(_f)) continue;
                array_push(_clean_frames, {
                    image : max(0, floor(cfg_num(_f[$ "image"], 0, 0, 255))),
                    duration : max(1, floor(cfg_num(_f[$ "duration"], 4, 1, 600))),
                    hurtboxes : is_array(_f[$ "hurtboxes"]) ? _f.hurtboxes : [],
                    hitboxes : is_array(_f[$ "hitboxes"]) ? _f.hitboxes : []
                });
            }

            if (array_length(_clean_frames) > 0) {
                _pack.animations[$ _akey] = {
                    sprite : string(_ad[$ "sprite"] ?? ""),
                    loop : cfg_bool(_ad[$ "loop"], true),
                    frames : _clean_frames
                };
            }
        }
    }

    _pack.loaded = true;
    return _pack;
}

function anim_free_pack(_pack) {
    if (!is_struct(_pack) || !is_struct(_pack[$ "sprites"])) return;
    var _names = variable_struct_get_names(_pack.sprites);
    for (var i = 0; i < array_length(_names); i++) {
        var _s = _pack.sprites[$ _names[i]];
        if (is_struct(_s) && sprite_exists(_s.asset)) {
            sprite_delete(_s.asset);
        }
    }
}

function sim_anim_set(_p, _anim_name) {
    if (_p.anim_name == _anim_name) return;
    _p.anim_name = _anim_name;
    _p.anim_frame = 0;
    _p.anim_timer = 0;
    _p.anim_done = false;
}

function sim_anim_step(_p) {
    if (is_undefined(_p.anim_pack) || !_p.anim_pack.loaded) return;
    var _anim = _p.anim_pack.animations[$ _p.anim_name];
    if (is_undefined(_anim)) {
        _anim = _p.anim_pack.animations[$ "idle"];
        if (is_undefined(_anim)) return;
    }

    var _f = _anim.frames[_p.anim_frame];
    _p.anim_timer++;
    if (_p.anim_timer >= _f.duration) {
        _p.anim_timer = 0;
        _p.anim_frame++;
        if (_p.anim_frame >= array_length(_anim.frames)) {
            if (_anim.loop) {
                _p.anim_frame = 0;
            } else {
                _p.anim_frame = array_length(_anim.frames) - 1;
                _p.anim_done = true;
            }
        }
    }
}

function sim_anim_current_frame(_p) {
    if (is_undefined(_p.anim_pack) || !_p.anim_pack.loaded) return undefined;
    var _anim = _p.anim_pack.animations[$ _p.anim_name];
    if (is_undefined(_anim)) _anim = _p.anim_pack.animations[$ "idle"];
    if (is_undefined(_anim)) return undefined;
    return {
        sprite_key : _anim.sprite,
        frame_data : _anim.frames[_p.anim_frame]
    };
}