class_name TouchControls
extends Control


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme = StoryUi.menu_theme()

	_make_action_button("↑", Vector2(50, -124), Vector2(36, 36), "move_up")
	_make_action_button("↓", Vector2(50, -48), Vector2(36, 36), "move_down")
	_make_action_button("←", Vector2(12, -86), Vector2(36, 36), "move_left")
	_make_action_button("→", Vector2(88, -86), Vector2(36, 36), "move_right")

	_make_action_button("Interact", Vector2(-108, -94), Vector2(96, 38), "interact", true)
	_make_action_button("Run", Vector2(-108, -50), Vector2(96, 38), "run", true)


func _make_action_button(
	label_text: String, offset: Vector2, btn_size: Vector2, action_name: String, right_aligned: bool = false
) -> void:
	var btn: Button = Button.new()
	btn.text = label_text
	btn.theme_type_variation = &"TianxuPrimary" if action_name == "interact" else &"TianxuQuiet"
	if not right_aligned:
		btn.add_theme_font_size_override("font_size", 34)
	btn.focus_mode = Control.FOCUS_NONE
	if action_name == "interact":
		btn.button_down.connect(func() -> void: _send_interact(true))
		btn.button_up.connect(func() -> void: _send_interact(false))
	else:
		btn.button_down.connect(func() -> void: Input.action_press(action_name))
		btn.button_up.connect(func() -> void: Input.action_release(action_name))
	add_child(btn)
	btn.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT if right_aligned else Control.PRESET_BOTTOM_LEFT)
	var scale_factor: float = 1.7
	btn.offset_left = offset.x * scale_factor
	btn.offset_top = offset.y * scale_factor
	btn.offset_right = (offset.x + btn_size.x) * scale_factor
	btn.offset_bottom = (offset.y + btn_size.y) * scale_factor


func _send_interact(pressed: bool) -> void:
	var event: InputEventAction = InputEventAction.new()
	event.action = &"interact"
	event.pressed = pressed
	Input.parse_input_event(event)
