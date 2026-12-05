function EngineState(_name) constructor {
    name  = _name;
    owner = undefined;
    on_enter    = function(_prev_name) {};
    on_step     = function() {};
    on_draw_gui = function() {};
    on_leave    = function(_next_name) {};
}

function engine_state_create(_name, _enter, _step, _draw, _leave) {
    var _s = new EngineState(_name);
    if (!is_undefined(_enter)) _s.on_enter    = method(_s, _enter);
    if (!is_undefined(_step))  _s.on_step     = method(_s, _step);
    if (!is_undefined(_draw))  _s.on_draw_gui = method(_s, _draw);
    if (!is_undefined(_leave)) _s.on_leave    = method(_s, _leave);
    return _s;
}

function StateMachine(_owner) constructor {
    owner   = _owner;
    states  = {};
    current = undefined;
    pending = "";

    add = function(_state) {
        _state.owner = owner;
        states[$ _state.name] = _state;
        return self;
    };

    change = function(_name) { pending = _name; };

    current_name = function() { return is_undefined(current) ? "" : current.name; };

    update = function() {
        if (pending != "") {
            var _name = pending;
            pending = "";
            var _next = states[$ _name];
            if (is_undefined(_next)) {
                engine_log("Estado inexistente: " + _name);
            } else {
                var _prev = current;
                if (!is_undefined(_prev)) _prev.on_leave(_name);
                current = _next;
                current.on_enter(is_undefined(_prev) ? "" : _prev.name);
            }
        }
        if (!is_undefined(current)) current.on_step();
    };

    draw_gui = function() {
        if (!is_undefined(current)) current.on_draw_gui();
    };
}