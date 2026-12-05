#macro ENGINE_VERSION    "0.1.0"
#macro ENGINE_ROOT       working_directory
#macro DIR_CHARS         "chars/"
#macro DIR_STAGES        "stages/"
#macro DIR_SOUND         "sound/"
#macro DIR_DATA          "data/"
#macro FILE_CONFIG       "data/config.json"
#macro FILE_SELECT_GRID  "data/select_grid.json"
#macro CHAR_MANIFEST     "char.json"
#macro STAGE_MANIFEST    "stage.json"
#macro CHAR_EXT			 ".ddef"
#macro STAGE_EXT		 ".ddef"
#macro FILE_PHYSICS      "data/physics.json"

function engine_path(_rel) { return ENGINE_ROOT + _rel; }

function engine_log(_msg) { show_debug_message("[ENGINE] " + string(_msg)); }

function engine_ensure_dirs() {
    var _dirs = [DIR_CHARS, DIR_STAGES, DIR_SOUND, DIR_DATA];
    for (var i = 0; i < array_length(_dirs); i++) {
        var _p = engine_path(_dirs[i]);
        if (!directory_exists(_p)) directory_create(_p);
    }
}

function dir_list_subfolders(_abs_path) {
    var _base = _abs_path;
    var _last = string_char_at(_base, string_length(_base));
    if (_last != "/" && _last != "\\") _base += "/";

    var _result = [];
    var _name = file_find_first(_base + "*", fa_directory);
    while (_name != "") {
        if (_name != "." && _name != ".." && directory_exists(_base + _name)) {
            array_push(_result, _name);
        }
        _name = file_find_next();
    }
    file_find_close();
    array_sort(_result, true);
    return _result;
}

function json_read_file(_path) {
    if (!file_exists(_path)) return undefined;
    var _buf = buffer_load(_path);
    if (_buf < 0) return undefined;
    var _text = buffer_read(_buf, buffer_text);
    buffer_delete(_buf);
    if (string_length(_text) > 0 && ord(string_char_at(_text, 1)) == 0xFEFF) {
        _text = string_delete(_text, 1, 1);
    }
    try {
        return json_parse(_text);
    } catch (_e) {
        engine_log("JSON inválido en " + _path + " :: " + string(_e.message));
        return undefined;
    }
}

function json_write_file(_path, _struct) {
    var _text = json_stringify(_struct, true);
    var _buf = buffer_create(string_byte_length(_text), buffer_fixed, 1);
    buffer_write(_buf, buffer_text, _text);
    buffer_save(_buf, _path);
    buffer_delete(_buf);
    return file_exists(_path);
}

function struct_fill_defaults(_target, _defaults) {
    var _changed = false;
    var _names = variable_struct_get_names(_defaults);
    for (var i = 0; i < array_length(_names); i++) {
        var _k = _names[i];
        var _dv = _defaults[$ _k];
        if (!variable_struct_exists(_target, _k)) {
            _target[$ _k] = _dv; _changed = true;
        } else if (is_struct(_dv)) {
            if (!is_struct(_target[$ _k])) { _target[$ _k] = _dv; _changed = true; }
            else if (struct_fill_defaults(_target[$ _k], _dv)) _changed = true;
        }
    }
    return _changed;
}

function json_load_or_create(_path, _defaults) {
    var _data = json_read_file(_path);
    var _write = false;
    if (!is_struct(_data)) {
        if (file_exists(_path)) file_copy(_path, _path + ".bak");
        _data = _defaults;
        _write = true;
    } else if (struct_fill_defaults(_data, _defaults)) {
        _write = true;
    }
    if (_write) {
        if (!json_write_file(_path, _data)) engine_log("No se pudo escribir " + _path + " (¿permisos?)");
    }
    return _data;
}