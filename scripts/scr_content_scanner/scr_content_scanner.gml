function content_load_entry(_kind, _kind_dir, _ext, _legacy_manifest, _folder, _errors) {
    var _root = engine_path(_kind_dir) + _folder + "/";
    var _mpath = manifest_find(_root, _folder, _ext, _legacy_manifest);
    if (_mpath == "") {
        array_push(_errors, _kind + " '" + _folder + "': falta archivo " + _ext);
        return undefined;
    }

    var _m = json_read_file(_mpath);
    if (!is_struct(_m)) {
        array_push(_errors, _kind + " '" + _folder + "': archivo de definición inválido");
        return undefined;
    }

    if (_kind == "char") {
        struct_fill_defaults(_m, ddef_defaults());
        ddef_sanitize(_m, _kind + " '" + _folder + "'", _errors);
    }

    var _info = is_struct(_m[$ "info"]) ? _m.info : _m;

    var _modes = _info[$ "game_modes"];
    if (!is_array(_modes) || array_length(_modes) == 0) _modes = ["traditional"];

    var _order = _info[$ "order"];
    _order = is_real(_order) ? floor(_order) : 9999;

    var _entry = {
        kind          : _kind,
        id            : string(_info[$ "id"]      ?? _folder),
        folder        : _folder,
        path          : _root,
        name          : string(_info[$ "name"]    ?? _folder),
        author        : string(_info[$ "author"]  ?? "?"),
        version       : string(_info[$ "version"] ?? "1.0"),
        order         : _order,
        game_modes    : _modes,
        stats         : _m[$ "stats"],
        body          : _m[$ "body"],
        manifest      : _m,
        manifest_file : _mpath,
        grid_slot     : -1,
        anim          : undefined
    };

    if (_kind == "char") {
        _entry.anim = anim_load_for_char(_entry, _errors);
    }

    return _entry;
}

function ContentRegistry() constructor {
    chars = [];  chars_by_id  = {};
    stages = []; stages_by_id = {};
    errors = [];

    clear = function() {
        for (var i = 0; i < array_length(chars); i++) {
            anim_free_pack(chars[i].anim);
        }
        chars = [];  chars_by_id  = {};
        stages = []; stages_by_id = {};
        errors = [];
    };

    add_entry = function(_e) {
        var _list = (_e.kind == "char") ? chars : stages;
        var _map  = (_e.kind == "char") ? chars_by_id : stages_by_id;
        if (variable_struct_exists(_map, _e.id)) {
            array_push(errors, _e.kind + " id duplicado '" + _e.id + "' (carpeta " + _e.folder + ") ignorado");
            return false;
        }
        _map[$ _e.id] = array_length(_list);
        array_push(_list, _e);
        return true;
    };

    get_char  = function(_id) { var _i = chars_by_id[$ _id];  return is_undefined(_i) ? undefined : chars[_i]; };
    get_stage = function(_id) { var _i = stages_by_id[$ _id]; return is_undefined(_i) ? undefined : stages[_i]; };

    dump = function() {
        engine_log("Personajes: " + string(array_length(chars)) + " | Escenarios: " + string(array_length(stages)));
        for (var i = 0; i < array_length(chars); i++)  engine_log("  [char " + string(i) + "] " + chars[i].id + " -> " + chars[i].name);
        for (var j = 0; j < array_length(stages); j++) engine_log("  [stage " + string(j) + "] " + stages[j].id + " -> " + stages[j].name);
        for (var k = 0; k < array_length(errors); k++) engine_log("  [WARN] " + errors[k]);
    };

    sort_entries = function() {
        var _cmp = function(_a, _b) {
            if (_a.order != _b.order) return _a.order - _b.order;
            if (_a.id < _b.id) return -1;
            if (_a.id > _b.id) return 1;
            return 0;
        };
        array_sort(chars, _cmp);
        array_sort(stages, _cmp);
        chars_by_id = {};
        stages_by_id = {};
        for (var i = 0; i < array_length(chars); i++) chars_by_id[$ chars[i].id] = i;
        for (var j = 0; j < array_length(stages); j++) stages_by_id[$ stages[j].id] = j;
    };
}

function ContentScanner(_registry) constructor {
    registry    = _registry;
    char_queue  = [];
    stage_queue = [];
    cursor = 0;
    phase  = "idle";
    total  = 0;
    done   = 0;

    start_scan = function() {
        registry.clear();
        char_queue  = dir_list_subfolders(engine_path(DIR_CHARS));
        stage_queue = dir_list_subfolders(engine_path(DIR_STAGES));
        total  = array_length(char_queue) + array_length(stage_queue);
        done   = 0;
        cursor = 0;
        phase  = "chars";
    };

    step = function(_budget_us) {
        var _t0 = get_timer();
        while (phase != "done") {
            if (phase == "chars") {
                if (cursor >= array_length(char_queue)) { phase = "stages"; cursor = 0; }
                else {
                    var _e = content_load_entry("char", DIR_CHARS, CHAR_EXT, CHAR_MANIFEST, char_queue[cursor], registry.errors);
                    if (!is_undefined(_e)) registry.add_entry(_e);
                    cursor++; done++;
                }
            } else if (phase == "stages") {
                if (cursor >= array_length(stage_queue)) { phase = "done"; }
                else {
                    var _s = content_load_entry("stage", DIR_STAGES, STAGE_EXT, STAGE_MANIFEST, stage_queue[cursor], registry.errors);
                    if (!is_undefined(_s)) registry.add_entry(_s);
                    cursor++; done++;
                }
            } else break;
            if (get_timer() - _t0 >= _budget_us) break;
        }
        return (phase == "done");
    };

    progress = function() { return (total > 0) ? done / total : 1; };
}