#macro INPUT_LEFT   1
#macro INPUT_RIGHT  2
#macro INPUT_UP     4
#macro INPUT_DOWN   8
#macro INPUT_A      16
#macro INPUT_B      32

function input_read_keyboard(_slot) {
    var _m = 0;
    if (_slot == 0) {
        if (keyboard_check(ord("A"))) _m |= INPUT_LEFT;
        if (keyboard_check(ord("D"))) _m |= INPUT_RIGHT;
        if (keyboard_check(ord("W"))) _m |= INPUT_UP;
        if (keyboard_check(ord("S"))) _m |= INPUT_DOWN;
        if (keyboard_check(ord("G"))) _m |= INPUT_A;
        if (keyboard_check(ord("H"))) _m |= INPUT_B;
    } else {
        if (keyboard_check(vk_left))  _m |= INPUT_LEFT;
        if (keyboard_check(vk_right)) _m |= INPUT_RIGHT;
        if (keyboard_check(vk_up))    _m |= INPUT_UP;
        if (keyboard_check(vk_down))  _m |= INPUT_DOWN;
        if (keyboard_check(ord("O"))) _m |= INPUT_A;
        if (keyboard_check(ord("P"))) _m |= INPUT_B;
    }
    if ((_m & INPUT_LEFT) != 0 && (_m & INPUT_RIGHT) != 0) _m &= ~(INPUT_LEFT | INPUT_RIGHT);
    if ((_m & INPUT_UP) != 0 && (_m & INPUT_DOWN) != 0) _m &= ~INPUT_DOWN;
    return _m;
}