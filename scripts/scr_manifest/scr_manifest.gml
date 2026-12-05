function manifest_find(_folder_abs, _folder_name, _ext, _legacy_name) {
    var _exact = _folder_abs + _folder_name + _ext;
    if (file_exists(_exact)) return _exact;

    var _list = [];
    var _n = file_find_first(_folder_abs + "*" + _ext, 0);
    while (_n != "") {
        if (string_lower(filename_ext(_n)) == _ext) array_push(_list, _n);
        _n = file_find_next();
    }
    file_find_close();

    if (array_length(_list) > 0) {
        array_sort(_list, true);
        return _folder_abs + _list[0];
    }

    var _legacy = _folder_abs + _legacy_name;
    if (file_exists(_legacy)) return _legacy;
    return "";
}