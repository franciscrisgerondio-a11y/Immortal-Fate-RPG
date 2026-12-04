class_name TouchControls
extends Control


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var t: Theme = AssetRegistry.get_theme()
	if t != null:
		theme = t

	_make_action_button("Up", Vector2(48, 356), Vector2(36, 36), "move_up")
	_make_action_button("Down", Vector2(48, 432), Vector2(36, 36), "move_down")
	_make_action_button("Left", Vector2(10, 394), Vector2(36, 36), "move_left")
	_make_action_button("Right", Vector2(86, 394), Vector2(36, 36), "move_right")

	_make_action_button("A", Vector2(582, 394), Vector2(44, 44), "interact")
	_make_action_button("B", Vector2(528, 420), Vector2(44, 44), "run")


func _make_action_button(label_text: String, pos: Vector2, btn_size: Vector2, action_name: String) -> void:
	var btn: Button = Button.new()
	btn.text = label_text
	btn.position = pos
	btn.size = btn_size
	btn.focus_mode = Control.FOCUS_NONE
	btn.button_down.connect(func() -> void: Input.action_press(action_name))
	btn.button_up.connect(func() -> void: Input.action_release(action_name))
	add_child(btn)
