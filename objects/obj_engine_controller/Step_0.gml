if (keyboard_check_pressed(vk_f1)) debug_overlay = !debug_overlay;
if (keyboard_check_pressed(vk_f2)) {
    config.game.mode = (config.game.mode == "traditional") ? "platform" : "traditional";
}
fsm.update();