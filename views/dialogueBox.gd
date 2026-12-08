class_name DialogueBox
extends Control

signal dialogue_finished()
signal line_changed(index: int)

const PANEL_HEIGHT: float = 272.0
const PORTRAIT_LIMIT: Vector2 = Vector2(320, 252)
const PORTRAIT_INSET: float = 46.0
const LISTENER_TINT: Color = Color(0.57, 0.57, 0.57)

var _label: Label = null
var _panel: PanelContainer
var _left_name: Label
var _right_name: Label
var _left_portrait: TextureRect
var _right_portrait: TextureRect
var _portrait_crops: Dictionary[Texture2D, Texture2D] = {}
var _continue_button: Button
var _lines: Array[String] = []
var _line_index: int = 0
var _visible_chars: float = 0.0
var _is_typing: bool = false
var _scene_entries: Array[Dictionary] = []
var _allow_cancel: bool = true


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = StoryUi.menu_theme()
	hide()
	gui_input.connect(_on_dialogue_input)

	var shade: ColorRect = ColorRect.new()
	shade.color = StoryUi.SHADE
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var dock: Control = Control.new()
	dock.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dock)
	StoryUi.bounds(dock, Vector4(0.0, 1.0, 1.0, 1.0))
	dock.offset_top = -PANEL_HEIGHT
	_left_portrait = _make_portrait(dock, 0.0)
	_right_portrait = _make_portrait(dock, 1.0)

	var fill: ColorRect = ColorRect.new()
	fill.color = Color("#211821")
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dock.add_child(fill)
	fill.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_panel = PanelContainer.new()
	_panel.mouse_filter = Control.MOUSE_FILTER_PASS
	_panel.gui_input.connect(_on_dialogue_input)
	dock.add_child(_panel)
	_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel_art: StyleBoxTexture = StoryUi.asset_box("dialogue_box", Vector4(30, 36, 30, 30), 32)
	if panel_art == null:
		_panel.add_theme_stylebox_override("panel", StoryUi.box(Color("#282029"), Color("#9c7a48"), 28))
	else:
		panel_art.region_rect = Rect2(panel_art.texture.get_image().get_used_rect())
		_panel.add_theme_stylebox_override("panel", panel_art)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	_panel.add_child(vbox)

	var names: HBoxContainer = HBoxContainer.new()
	vbox.add_child(names)
	_left_name = _make_name(names)
	_right_name = _make_name(names)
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


func _make_name(parent: HBoxContainer) -> Label:
	var label: Label = Label.new()
	label.theme_type_variation = &"TianxuHeading"
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_theme_font_size_override("font_size", 31)
	label.add_theme_color_override("font_color", Color("#f0cb86"))
	parent.add_child(label)
	return label


func _make_portrait(parent: Control, side: float) -> TextureRect:
	var portrait: TextureRect = TextureRect.new()
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	parent.add_child(portrait)
	StoryUi.bounds(portrait, Vector4(side, 0.0, side, 0.0))
	return portrait


func _dock_portrait(portrait: TextureRect, art: Texture2D, on_right: bool, speaking: bool) -> void:
	portrait.visible = art != null
	portrait.modulate = Color.WHITE if speaking else LISTENER_TINT
	if art == null:
		return
	if not _portrait_crops.has(art):
		var crop: Rect2 = Rect2(art.get_image().get_used_rect())
		var texture: AtlasTexture = AtlasTexture.new()
		texture.atlas = art
		texture.region = crop if crop.has_area() else Rect2(Vector2.ZERO, art.get_size())
		texture.filter_clip = true
		_portrait_crops[art] = texture
	if portrait.texture == _portrait_crops[art]:
		return
	portrait.flip_h = AssetRegistry.portrait_faces_left(art) != on_right
	portrait.texture = _portrait_crops[art]
	var extent: Vector2 = portrait.texture.get_size()
	extent *= minf(PORTRAIT_LIMIT.x / extent.x, PORTRAIT_LIMIT.y / extent.y)
	portrait.offset_left = -PORTRAIT_INSET - extent.x if on_right else PORTRAIT_INSET
	portrait.offset_right = portrait.offset_left + extent.x
	portrait.offset_top = -extent.y + 2.0
	portrait.offset_bottom = 2.0


func set_participants(speaker: String = "", listener: String = "",
	speaker_art: Texture2D = null, listener_art: Texture2D = null, speaker_on_left: bool = false) -> void:
	if speaker.is_empty():
		speaker_art = null
		listener_art = null
	elif listener.is_empty():
		listener_art = null
	_dock_portrait(_left_portrait, speaker_art if speaker_on_left else listener_art, false, speaker_on_left)
	_dock_portrait(_right_portrait, listener_art if speaker_on_left else speaker_art, true, not speaker_on_left)
	var listener_name: String = listener if speaker_art != null and listener_art != null else ""
	_left_name.text = speaker if speaker_on_left else listener_name
	_right_name.text = listener_name if speaker_on_left else speaker
	_left_name.visible = not _left_name.text.is_empty()
	_right_name.visible = not _right_name.text.is_empty()
	_right_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if _right_portrait.visible else HORIZONTAL_ALIGNMENT_LEFT
	_left_name.get_parent().visible = _left_name.visible or _right_name.visible


func start_dialogue(lines: Array[String], speaker: String = "", listener: String = "",
	speaker_art: Texture2D = null, listener_art: Texture2D = null) -> void:
	_scene_entries.clear()
	_allow_cancel = true
	set_participants(speaker, listener, speaker_art, listener_art)
	_lines = lines.duplicate()
	if _lines.is_empty():
		dialogue_finished.emit()
		return
	_line_index = 0
	visible = true
	_show_current_line()


func start_scene(entries: Array[Dictionary], allow_cancel: bool = false) -> void:
	# Entries already contain resolved display names and portrait textures.
	# Keeping speaker changes here also covers keyboard/touch advancement.
	_scene_entries = entries.duplicate()
	_allow_cancel = allow_cancel
	_lines.clear()
	for entry: Dictionary in _scene_entries:
		_lines.append(str(entry.get("text", "")))
	if _lines.is_empty():
		dialogue_finished.emit()
		return
	_line_index = 0
	visible = true
	_show_current_line()


func _show_current_line() -> void:
	if not _scene_entries.is_empty():
		var entry: Dictionary = _scene_entries[_line_index]
		set_participants(str(entry.get("speaker", "")), str(entry.get("listener", "")),
			entry.get("speaker_art"), entry.get("listener_art"), entry.get("speaker_on_left", false))
	_label.text = _lines[_line_index]
	_label.visible_characters = 0
	_visible_chars = 0.0
	_is_typing = true
	line_changed.emit(_line_index)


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
	if visible and _allow_cancel:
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
