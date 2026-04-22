extends Node
## Registers default actions once so gameplay reads InputMap instead of raw scancodes.

var debug_freeze_enemies: bool = false
var debug_show_enemy_health_bars: bool = false


func _ready() -> void:
	_ensure_key_action("move_forward", KEY_W)
	_ensure_key_action("move_back", KEY_S)
	_ensure_key_action("move_left", KEY_A)
	_ensure_key_action("move_right", KEY_D)
	_ensure_key_action("jump", KEY_SPACE)
	_ensure_mouse_action("paint", MOUSE_BUTTON_LEFT)
	_ensure_key_action("reset_paint", KEY_R)
	_ensure_key_action("pause", KEY_ESCAPE)
	_ensure_key_action("debug_toggle_enemy_freeze", KEY_P)
	_ensure_key_action("debug_toggle_enemy_health_bars", KEY_H)
	var color_keys: Array[Key] = [KEY_1, KEY_2, KEY_3, KEY_4]
	for i in range(color_keys.size()):
		_ensure_key_action("color_%d" % (i + 1), color_keys[i])


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("debug_toggle_enemy_freeze"):
		debug_freeze_enemies = not debug_freeze_enemies
	if Input.is_action_just_pressed("debug_toggle_enemy_health_bars"):
		debug_show_enemy_health_bars = not debug_show_enemy_health_bars


func _ensure_key_action(action: StringName, keycode: Key) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action)
	var ke := InputEventKey.new()
	ke.keycode = keycode
	InputMap.action_add_event(action, ke)


func _ensure_mouse_action(action: StringName, button: MouseButton) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action)
	var mb := InputEventMouseButton.new()
	mb.button_index = button
	InputMap.action_add_event(action, mb)
