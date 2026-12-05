function engine_states_register(_fsm) {

    _fsm.add(engine_state_create("loading",
        function(_prev) {
            owner.scanner.start_scan();
        },
        function() {
            if (owner.scanner.step(8000)) {
                owner.content.sort_entries();
                owner.content.dump();
                owner.select_grid = select_grid_build(owner.select_layout, owner.content.chars);
                owner.select_state.cursor = select_grid_first_active(owner.select_grid);
                owner.fsm.change("main_menu");
            }
        },
        function() {
            var _w = display_get_gui_width(), _h = display_get_gui_height();
            var _p = owner.scanner.progress();
            draw_set_halign(fa_center); draw_set_valign(fa_middle);
            draw_set_color(c_white);
            draw_text(_w / 2, _h / 2 - 30, "Escaneando contenido...");
            draw_rectangle(_w / 2 - 150, _h / 2, _w / 2 + 150, _h / 2 + 14, true);
            draw_rectangle(_w / 2 - 150, _h / 2, _w / 2 - 150 + 300 * _p, _h / 2 + 14, false);
            draw_set_halign(fa_left); draw_set_valign(fa_top);
        },
        undefined
    ));

    _fsm.add(engine_state_create("main_menu",
        function(_prev) {
            owner.menu_state.cursor = 0;
        },
        function() {
            var _items = 4;
            var _dy = keyboard_check_pressed(vk_down) - keyboard_check_pressed(vk_up);
            if (_dy != 0) {
                owner.menu_state.cursor = (owner.menu_state.cursor + _dy + _items) mod _items;
            }

            if (keyboard_check_pressed(vk_enter)) {
                var _sel = owner.menu_state.cursor;
                if (_sel == 0) {
                    owner.match_type = "versus";
                    owner.fsm.change("char_select");
                } else if (_sel == 1) {
                    owner.match_type = "training";
                    owner.fsm.change("char_select");
                } else if (_sel == 2) {
                    owner.fsm.change("options");
                } else if (_sel == 3) {
                    game_end();
                }
            }
        },
        function() {
            var _w = display_get_gui_width();
            var _h = display_get_gui_height();
            var _opciones = ["VERSUS", "ENTRENAMIENTO", "OPCIONES", "SALIR"];

            draw_set_halign(fa_center);
            draw_set_valign(fa_middle);

            draw_set_color(c_yellow);
            draw_text_transformed(_w / 2, _h * 0.25, "DOJO ENGINE", 2.5, 2.5, 0);

            draw_set_color(c_ltgray);
            draw_text(_w / 2, _h * 0.33, "Modo de reglas: " + string_upper(owner.config.game.mode));

            for (var i = 0; i < array_length(_opciones); i++) {
                var _y = _h * 0.48 + i * 44;
                var _elegido = (i == owner.menu_state.cursor);
                draw_set_color(_elegido ? c_yellow : c_white);
                var _texto = _elegido ? "> " + _opciones[i] + " <" : _opciones[i];
                draw_text(_w / 2, _y, _texto);
            }

            draw_set_color(c_gray);
            draw_text(_w / 2, _h - 32, "Flechas: navegar  |  Enter: seleccionar  |  F2: cambiar modo");
            draw_set_halign(fa_left);
            draw_set_valign(fa_top);
            draw_set_color(c_white);
        },
        undefined
    ));

    _fsm.add(engine_state_create("options",
        function(_prev) {
            owner.menu_state.options_cursor = 0;
        },
        function() {
            var _total = 4;
            var _dy = keyboard_check_pressed(vk_down) - keyboard_check_pressed(vk_up);
            if (_dy != 0) {
                owner.menu_state.options_cursor = (owner.menu_state.options_cursor + _dy + _total) mod _total;
            }

            var _dx = keyboard_check_pressed(vk_right) - keyboard_check_pressed(vk_left);
            var _cur = owner.menu_state.options_cursor;
            var _cfg = owner.config;

            if (_dx != 0) {
                if (_cur == 0) {
                    _cfg.game.mode = (_cfg.game.mode == "traditional") ? "platform" : "traditional";
                } else if (_cur == 1) {
                    _cfg.video.fullscreen = !_cfg.video.fullscreen;
                    engine_config_apply(_cfg);
                } else if (_cur == 2) {
                    _cfg.audio.master = clamp(round((_cfg.audio.master + _dx * 0.1) * 10) / 10, 0, 1);
                    audio_master_gain(_cfg.audio.master);
                }
            }

            if (keyboard_check_pressed(vk_escape) || (keyboard_check_pressed(vk_enter) && _cur == 3)) {
                engine_config_save(_cfg);
                owner.fsm.change("main_menu");
            }
        },
        function() {
            var _w = display_get_gui_width();
            var _h = display_get_gui_height();
            var _cfg = owner.config;

            var _filas = [
                "Modo de juego: < " + _cfg.game.mode + " >",
                "Pantalla completa: < " + (_cfg.video.fullscreen ? "SI" : "NO") + " >",
                "Volumen general: < " + string(round(_cfg.audio.master * 100)) + "% >",
                "Guardar y volver"
            ];

            draw_set_halign(fa_center);
            draw_set_valign(fa_middle);
            draw_set_color(c_yellow);
            draw_text_transformed(_w / 2, _h * 0.25, "OPCIONES", 2, 2, 0);

            for (var i = 0; i < array_length(_filas); i++) {
                var _y = _h * 0.45 + i * 44;
                var _sel = (i == owner.menu_state.options_cursor);
                draw_set_color(_sel ? c_yellow : c_white);
                draw_text(_w / 2, _y, _filas[i]);
            }

            draw_set_color(c_gray);
            draw_text(_w / 2, _h - 32, "Izquierda/Derecha: cambiar  |  Esc: guardar y volver");
            draw_set_halign(fa_left);
            draw_set_valign(fa_top);
            draw_set_color(c_white);
        },
        undefined
    ));

    _fsm.add(engine_state_create("char_select",
        function(_prev) {
            owner.select_state.p1 = -1;
            owner.select_state.p2 = -1;
        },
        function() {
            var _g = owner.select_grid;
            var _ss = owner.select_state;
            var _dx = keyboard_check_pressed(vk_right) - keyboard_check_pressed(vk_left);
            var _dy = keyboard_check_pressed(vk_down)  - keyboard_check_pressed(vk_up);
            if (_dx != 0 || _dy != 0) {
                var _cur = _g.slots[_ss.cursor];
                var _col = _cur.col, _row = _cur.row;
                repeat (_g.columns * _g.rows) {
                    _col = (_col + _dx + _g.columns) mod _g.columns;
                    _row = (_row + _dy + _g.rows) mod _g.rows;
                    if (_g.slots[_row * _g.columns + _col].active) break;
                }
                _ss.cursor = _row * _g.columns + _col;
            }

            if (keyboard_check_pressed(vk_enter)) {
                var _sl = _g.slots[_ss.cursor];
                if (_sl.char_index >= 0) {
                    if (_ss.p1 < 0) {
                        _ss.p1 = _sl.char_index;
                    } else {
                        _ss.p2 = _sl.char_index;
                        owner.fsm.change("battle");
                    }
                }
            }

            if (keyboard_check_pressed(vk_backspace)) {
                if (_ss.p1 >= 0) _ss.p1 = -1;
            }

            if (keyboard_check_pressed(vk_escape)) {
                owner.fsm.change("main_menu");
                return;
            }

            var _ns = array_length(owner.content.stages);
            if (keyboard_check_pressed(vk_tab) && _ns > 0) {
                _ss.stage = (_ss.stage + 1) mod _ns;
            }
        },
        function() {
            var _g = owner.select_grid, _L = owner.select_layout;
            var _ss = owner.select_state;
            var _cw = _L.cell_width, _ch = _L.cell_height, _sp = _L.spacing;
            var _tw = _g.columns * _cw + (_g.columns - 1) * _sp;
            var _th = _g.rows    * _ch + (_g.rows    - 1) * _sp;
            var _ox = (display_get_gui_width()  - _tw) / 2;
            var _oy = (display_get_gui_height() - _th) / 2;

            draw_set_halign(fa_center); draw_set_valign(fa_middle);
            for (var i = 0; i < array_length(_g.slots); i++) {
                var _s = _g.slots[i];
                if (!_s.active) continue;
                var _x = _ox + _s.col * (_cw + _sp);
                var _y = _oy + _s.row * (_ch + _sp);
                if (_s.char_index >= 0) {
                    draw_set_color(c_dkgray);  draw_rectangle(_x, _y, _x + _cw, _y + _ch, false);
                    draw_set_color(c_white);   draw_text(_x + _cw / 2, _y + _ch / 2, owner.content.chars[_s.char_index].name);
                }
                draw_set_color(i == _ss.cursor ? c_yellow : c_gray);
                draw_rectangle(_x, _y, _x + _cw, _y + _ch, true);
            }
            draw_set_color(c_white);
            draw_set_halign(fa_left); draw_set_valign(fa_top);
            draw_text(16, 16, "[" + string_upper(owner.match_type) + "]  Slots: " + string(_g.filled) + "/" + string(_g.capacity)
                + (_g.expanded_rows > 0 ? " (+" + string(_g.expanded_rows) + " filas auto)" : ""));

            var _n1 = (_ss.p1 >= 0) ? owner.content.chars[_ss.p1].name : "---";
            var _n2 = (_ss.p2 >= 0) ? owner.content.chars[_ss.p2].name : "---";
            var _sn = (array_length(owner.content.stages) > 0) ? owner.content.stages[_ss.stage].name : "(sin escenario)";
            draw_text(16, 40, "P1: " + _n1 + "   P2: " + _n2 + "   Escenario: " + _sn + "   Modo: " + owner.config.game.mode);
            draw_text(16, 64, "Enter: elegir | Backspace: deshacer | Tab: escenario | F2: modo | Esc: menu");

            var _sel = _g.slots[_ss.cursor];
            if (_sel.char_index >= 0) {
                var _c = owner.content.chars[_sel.char_index];
                var _p = char_resolve_physics(_c, owner.physics, owner.config.game.mode);
                draw_text(16, display_get_gui_height() - 110,
                    _c.name + (_c.order == 9999 ? "  (sin order)" : "  (order " + string(_c.order) + ")") + "\n"
                    + "life: " + string(_c.stats.life) + "  weight: " + string(_c.stats.weight) + "\n"
                    + "gravity: " + string(_p.gravity) + "  jump: " + string(_p.jump_speed));
            }
        },
        undefined
    ));

    _fsm.add(engine_state_create("battle",
        function(_prev) {
            battle_start(owner);
        },
        function() {
            if (keyboard_check_pressed(vk_escape)) {
                owner.fsm.change("char_select");
                return;
            }
            if (keyboard_check_pressed(ord("R")) || owner.battle.sim.mode != owner.config.game.mode) {
                battle_start(owner);
            }
            var _inputs = [input_read_keyboard(0), input_read_keyboard(1)];
            sim_step(owner.battle.sim, _inputs);
        },
        function() {
            battle_draw(owner);
        },
        undefined
    ));
}