fsm.draw_gui();

if (debug_overlay) {
    draw_set_color(c_lime);
    draw_text(8, display_get_gui_height() - 56,
        "Engine v" + ENGINE_VERSION + "  |  estado: " + fsm.current_name()
        + "  |  fps: " + string(fps_real) + "\n"
        + "chars: " + string(array_length(content.chars))
        + "  stages: " + string(array_length(content.stages))
        + "  avisos: " + string(array_length(content.errors)));
    draw_set_color(c_white);
}