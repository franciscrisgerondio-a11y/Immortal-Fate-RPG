class_name DialogueBox
extends Control

signal dialogue_finished()

var _label: Label = null
var _speaker: Label
var _prompt_label: Label = null
var _lines: Array[String] = []
var _line_index: int = 0
var _visible_chars: float = 0.0
var _is_typing: bool = false


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	visible = false
	var t: Theme = AssetRegistry.get_theme()
	if t != null:
		theme = t

	var panel: PanelContainer = PanelContainer.new()
	panel.anchor_left = 0.05
	panel.anchor_right = 0.95
	panel.anchor_top = 0.70
	panel.anchor_bottom = 0.96
	add_child(panel)

	var vbox: VBoxContainer = VBoxContainer.new()
	panel.add_child(vbox)

	_speaker = Label.new()
	vbox.add_child(_speaker)
	_label = Label.new()
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(_label)

	_prompt_label = Label.new()
	_prompt_label.text = "[Space/Enter/A] Continue"
	_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	vbox.add_child(_prompt_label)


func start_dialogue(lines: Array[String], speaker: String = "") -> void:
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
	_visible_chars += delta * Config.TYPEWRITER_CHARS_PER_SEC
	var total: int = _label.text.length()
	if int(_visible_chars) >= total:
		_label.visible_characters = -1
		_is_typing = false
	else:
		_label.visible_characters = int(_visible_chars)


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
