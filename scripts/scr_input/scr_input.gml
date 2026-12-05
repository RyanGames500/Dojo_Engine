#macro INPUT_LEFT  (1 << 0)
#macro INPUT_RIGHT (1 << 1)
#macro INPUT_UP    (1 << 2)
#macro INPUT_DOWN  (1 << 3)
#macro INPUT_A     (1 << 4)
#macro INPUT_B     (1 << 5)
#macro INPUT_C     (1 << 6)

function input_read_keyboard(_slot) {
    var _m = 0;
    if (_slot == 0) {
        if (keyboard_check(ord("A"))) _m |= INPUT_LEFT;
        if (keyboard_check(ord("D"))) _m |= INPUT_RIGHT;
        if (keyboard_check(ord("W"))) _m |= INPUT_UP;
        if (keyboard_check(ord("S"))) _m |= INPUT_DOWN;
        if (keyboard_check(ord("Z")) || keyboard_check(ord("J"))) _m |= INPUT_A;
        if (keyboard_check(ord("X")) || keyboard_check(ord("K"))) _m |= INPUT_B;
        if (keyboard_check(ord("C")) || keyboard_check(ord("L"))) _m |= INPUT_C;
    } else {
        if (keyboard_check(vk_left))  _m |= INPUT_LEFT;
        if (keyboard_check(vk_right)) _m |= INPUT_RIGHT;
        if (keyboard_check(vk_up))    _m |= INPUT_UP;
        if (keyboard_check(vk_down))  _m |= INPUT_DOWN;
        if (keyboard_check(vk_numpad1) || keyboard_check(ord("U"))) _m |= INPUT_A;
        if (keyboard_check(vk_numpad2) || keyboard_check(ord("I"))) _m |= INPUT_B;
        if (keyboard_check(vk_numpad3) || keyboard_check(ord("O"))) _m |= INPUT_C;
    }
    return _m;
}