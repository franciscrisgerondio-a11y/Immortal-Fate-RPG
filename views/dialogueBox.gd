class_name DialogueBox
extends Control

signal dialogue_finished()

var _label: Label = null
var _speaker: Label
var _listener_portrait: Label
var _speaker_portrait: Label
var _continue_button: Button
var _lines: Array[String] = []
var _line_index: int = 0
var _visible_chars: float = 0.0
var _is_typing: bool = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hide()
	gui_input.connect(_on_dialogue_input)

	var shade: ColorRect = ColorRect.new()
	shade.color = Color("#0b1218a8")
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_listener_portrait = StoryUi.portrait(self, Vector4(0.12, 0.19, 0.36, 0.69), Color("#24403e"))
	_speaker_portrait = StoryUi.portrait(self, Vector4(0.64, 0.13, 0.88, 0.69), Color("#394159"))

	var panel: PanelContainer = PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_PASS
	panel.gui_input.connect(_on_dialogue_input)
	add_child(panel)
	StoryUi.bounds(panel, Vector4(0.06, 0.68, 0.94, 0.96))
	var panel_art: StyleBox = StoryUi.asset_box("dialogue_box", Vector4(30, 36, 30, 30), 32)
	if panel_art == null:
		panel_art = StoryUi.box(Color("#282029"), Color("#9c7a48"), 28)
	panel.add_theme_stylebox_override("panel", panel_art)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	panel.add_child(vbox)

	_speaker = Label.new()
	_speaker.add_theme_font_size_override("font_size", 31)
	_speaker.add_theme_color_override("font_color", Color("#f0cb86"))
	vbox.add_child(_speaker)
	_label = Label.new()
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_label.add_theme_font_size_override("font_size", 30)
	_label.add_theme_color_override("font_color", Color("#fff0d5"))
	vbox.add_child(_label)

	_continue_button = Button.new()
	_continue_button.text = "Continue  ›"
	_continue_button.tooltip_text = "Space or Enter"
	_continue_button.focus_mode = Control.FOCUS_NONE
	_continue_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	StoryUi.style_button(_continue_button)
	_continue_button.pressed.connect(advance)
	vbox.add_child(_continue_button)


func start_dialogue(lines: Array[String], speaker: String = "", listener: String = "",
	speaker_art: Texture2D = null, listener_art: Texture2D = null) -> void:
	StoryUi.set_portrait_art(_speaker_portrait, speaker_art)
	StoryUi.set_portrait_art(_listener_portrait, listener_art)
	_listener_portrait.get_parent().visible = not listener.is_empty() and not speaker.is_empty()
	_speaker_portrait.get_parent().visible = not speaker.is_empty()
	_listener_portrait.text = listener
	_speaker_portrait.text = speaker
	_speaker.text = speaker
	_speaker.visible = not speaker.is_empty()
	_lines = lines.duplicate()
	if _lines.is_empty():
		dialogue_finished.emit()
		return
	_line_index = 0
	visible = true
	_show_current_line()


func _show_current_line() -> void:
	_label.text = _lines[_line_index]
	_label.visible_characters = 0
	_visible_chars = 0.0
	_is_typing = true


func _process(delta: float) -> void:
	if not visible or not _is_typing:
		return
	_visible_chars += delta * Config.TYPEWRITER_CHARS_PER_SEC * (4.0 if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) else 1.0)
	var total: int = _label.text.length()
	if int(_visible_chars) >= total:
		_label.visible_characters = -1
		_is_typing = false
	else:
		_label.visible_characters = int(_visible_chars)


func _on_dialogue_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			advance()
			get_viewport().set_input_as_handled()
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			cancel()
			get_viewport().set_input_as_handled()


func cancel() -> void:
	if visible:
		visible = false
		dialogue_finished.emit()


func advance() -> void:
	if not visible:
		return
	if _is_typing:
		_label.visible_characters = -1
		_is_typing = false
		return
	_line_index += 1
	if _line_index >= _lines.size():
		visible = false
		dialogue_finished.emit()
	else:
		_show_current_line()
