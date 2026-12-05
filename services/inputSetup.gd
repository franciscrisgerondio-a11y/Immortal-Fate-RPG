class_name InputSetup
extends RefCounted


static func register() -> void:
	_register_action(&"move_up", [KEY_W, KEY_UP])
	_register_action(&"move_down", [KEY_S, KEY_DOWN])
	_register_action(&"move_left", [KEY_A, KEY_LEFT])
	_register_action(&"move_right", [KEY_D, KEY_RIGHT])
	_register_action(&"interact", [KEY_Z, KEY_ENTER, KEY_SPACE])
	_register_action(&"run", [KEY_SHIFT, KEY_X])
	_register_action(&"menu", [KEY_ESCAPE, KEY_TAB])


static func _register_action(action: StringName, physical_keys: Array[Key]) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action)
	for physical_key: Key in physical_keys:
		var event: InputEventKey = InputEventKey.new()
		event.physical_keycode = physical_key
		InputMap.action_add_event(action, event)
