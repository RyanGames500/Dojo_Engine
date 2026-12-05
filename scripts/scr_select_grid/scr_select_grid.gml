function select_layout_defaults() {
    return {
        layout_version : 1,
        columns     : 4,
        rows        : 4,
        cell_width  : 96,
        cell_height : 96,
        spacing     : 8,
        auto_expand : true,
        mask : []
    };
}

function select_grid_build(_layout, _chars) {
    var _mask = _layout[$ "mask"];
    var _has_mask = is_array(_mask) && array_length(_mask) > 0;
    var _cols = max(1, floor(_layout.columns));
    var _rows = max(1, floor(_layout.rows));

    if (_has_mask) {
        _rows = array_length(_mask);
        _cols = 1;
        for (var i = 0; i < _rows; i++) _cols = max(_cols, string_length(string(_mask[i])));
    }

    var _slots = [];
    var _capacity = 0;
    for (var r = 0; r < _rows; r++) {
        for (var c = 0; c < _cols; c++) {
            var _active = true;
            if (_has_mask) {
                var _line = string(_mask[r]);
                _active = (c < string_length(_line)) && (string_char_at(_line, c + 1) != ".");
            }
            array_push(_slots, { index : array_length(_slots), col : c, row : r, active : _active, char_index : -1 });
            if (_active) _capacity++;
        }
    }

    var _count = array_length(_chars);
    var _expanded = 0;
    if (_layout.auto_expand) {
        while (_capacity < _count) {
            for (var c2 = 0; c2 < _cols; c2++) {
                array_push(_slots, { index : array_length(_slots), col : c2, row : _rows, active : true, char_index : -1 });
            }
            _rows++; _capacity += _cols; _expanded++;
        }
    }

    var _ci = 0;
    for (var s = 0; s < array_length(_slots); s++) {
        if (_slots[s].active && _ci < _count) {
            _slots[s].char_index = _ci;
            _chars[_ci].grid_slot = s;
            _ci++;
        }
    }

    return {
        columns  : _cols,
        rows     : _rows,
        slots    : _slots,
        capacity : _capacity,
        filled   : _ci,
        hidden   : max(0, _count - _ci),
        expanded_rows : _expanded
    };
}

function select_grid_first_active(_grid) {
    for (var i = 0; i < array_length(_grid.slots); i++) if (_grid.slots[i].active) return i;
    return 0;
}