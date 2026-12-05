if (variable_global_exists("engine") && instance_exists(global.engine) && global.engine != id) {
    instance_destroy();
    exit;
}
global.engine = id;
persistent = true;
game_set_speed(60, gamespeed_fps);

engine_ensure_dirs();
config = engine_config_load();
engine_config_apply(config);
global.config = config;
debug_overlay = config.debug.overlay;

content       = new ContentRegistry();
scanner       = new ContentScanner(content);
select_layout = json_load_or_create(engine_path(FILE_SELECT_GRID), select_layout_defaults());
physics       = json_load_or_create(engine_path(FILE_PHYSICS), physics_defaults());
select_grid   = undefined;
select_state  = { cursor : 0, p1 : -1, p2 : -1, stage : 0 };
menu_state    = { cursor : 0, options_cursor : 0 };
match_type    = "versus";
battle        = undefined;

fsm = new StateMachine(id);
engine_states_register(fsm);
fsm.change("loading");