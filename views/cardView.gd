class_name CardView
extends Control

signal card_clicked(hand_index: int)

const FACE_SIZE := Vector2(236, 341)
const HAND_SIZE := Vector2(236, 366)
const PARCHMENT := Color("#e8dcc0")
const INK := Color("#261d14")
const FRAME_VIEWBOX := Vector2(360, 520)
const ART_WINDOW := Rect2(0.066667, 0.05, 0.866666, 0.484615)
const TITLE_BAND := Rect2(0.066667, 0.534615, 0.866666, 0.126923)
const RULES_BOX := Rect2(0.066667, 0.661538, 0.866666, 0.203847)
const STAT_BAND := Rect2(0.066667, 0.865385, 0.866666, 0.084615)
const SKILL_ICON_SIZE := Vector2(0.58, 0.38) * 1.18
const FRAME_COLORS: Dictionary[String, Color] = {
	"dark": Color("#3c2329"), "righteous": Color("#265d5c"), "spirit": Color("#355d41"),
}

var _hand_index: int = -1
var _face: Control
var _play_button: Button
var _action_label: Label
var _outline: Panel
var _highlight_enabled: bool = true
var _playable: bool = false
var _serif: SystemFont


func _ready() -> void:
	size = HAND_SIZE
	pivot_offset = Vector2(FACE_SIZE.x / 2.0, FACE_SIZE.y)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_serif = SystemFont.new()
	_serif.font_names = PackedStringArray(["Georgia", "Times New Roman", "Liberation Serif"])
	_serif.font_weight = 700
	_face = Control.new()
	_face.size = HAND_SIZE
	_face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_face)

	_play_button = Button.new()
	_play_button.size = HAND_SIZE
	_play_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for style: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		_play_button.add_theme_stylebox_override(style, StyleBoxEmpty.new())
	_play_button.pressed.connect(func() -> void: card_clicked.emit(_hand_index))
	_play_button.mouse_entered.connect(_update_highlight)
	_play_button.mouse_exited.connect(_update_highlight)
	_play_button.focus_entered.connect(_update_highlight)
	_play_button.focus_exited.connect(_update_highlight)
	add_child(_play_button)


func bind_card(card: CardDef, hand_index: int, cooldown_remaining: int, playable: bool, inspectable: bool = false) -> void:
	_hand_index = hand_index
	if card == null:
		_play_button.disabled = true
		return
	for child: Node in _face.get_children():
		_face.remove_child(child)
		child.queue_free()

	var art: Dictionary = AssetRegistry.get_card_art(card)
	var realm: String = art.get("realm", "spirit")
	var frame: Texture2D = AssetRegistry.get_texture("card_frame_" + realm)
	var enamel: Color = FRAME_COLORS.get(realm, FRAME_COLORS["spirit"])

	_panel(Rect2(0.005, 0.005, 0.99, 0.99), enamel.darkened(0.6), Color("#ad8f58"), 11)
	_panel(ART_WINDOW, Color("#283839"))
	var illustration: Texture2D = AssetRegistry.get_card_illustration(art)
	if illustration != null:
		_texture(illustration, ART_WINDOW, TextureRect.STRETCH_KEEP_ASPECT_COVERED)
	else:
		_draw_fallback_art(card, art.get("backgroundId", ""))
	_panel(TITLE_BAND, enamel)
	_panel(RULES_BOX, PARCHMENT)
	_panel(STAT_BAND, enamel.darkened(0.64))
	if frame != null:
		_texture(frame, Rect2(0.0, 0.0, 1.0, 1.0), TextureRect.STRETCH_SCALE)

	var name_size: int = 15 if card.display_name.length() > 23 else 18
	_label(card.display_name, Rect2(0.105, 0.548, 0.79, 0.053), name_size, PARCHMENT, true)
	var category: String = str(CardDef.CardType.keys()[card.card_type]).capitalize()
	var subtitle: String = "%s · %s · %s" % [card.school_id, card.slot_code, category]
	_panel(Rect2(0.25, 0.610, 0.50, 0.033), enamel.darkened(0.55), Color("#806841"), 4)
	_label(subtitle.to_upper(), Rect2(0.14, 0.603, 0.72, 0.046), 10, PARCHMENT)
	var tier: String = str(art.get("tier", ""))
	var details: String = "Realm %d · CD %d" % [card.required_realm, card.cooldown]
	if not tier.is_empty():
		details = "%s · %s" % [tier, details]
	_label(details, Rect2(0.09, 0.673, 0.82, 0.042), 13, INK, true)
	_label(card.effect_text, Rect2(0.105, 0.720, 0.79, 0.132), 12, INK, false, true)

	_stat("QI", card.qi_cost, 100.0)
	_stat("CD", cooldown_remaining, 180.0)
	_stat("RLM", card.required_realm, 260.0)
	var cost_badge := Rect2(0.080, 0.065, 0.105, 0.064)
	_panel(cost_badge, Color("#211b18"), Color("#ad8f58"), 5)
	_label(str(card.qi_cost), cost_badge, 17, PARCHMENT, true)
	_outline = _panel(Rect2(0.005, 0.005, 0.99, 0.99), Color.TRANSPARENT, Color("#a2e7ed"), 8)

	_action_label = _label("", Rect2(0.08, 1.002, 0.84, 0.065), 14, Color("#c9e9e1"))
	_action_label.hide()
	var action: String = "Inspect" if inspectable else ("Play" if playable else "Unavailable")
	_play_button.accessibility_description = action
	_playable = playable
	_play_button.disabled = not (playable or inspectable)
	_play_button.tooltip_text = "%s · %d Qi · Realm %d\nCooldown: %d (%d remaining)\n%s" % [
		card.display_name, card.qi_cost, card.required_realm, card.cooldown, cooldown_remaining, card.effect_text,
	]
	_play_button.accessibility_name = card.display_name
	_update_highlight()


func set_play_text(text: String) -> void:
	if _action_label != null:
		_action_label.text = text
		_action_label.visible = not text.is_empty()
	_play_button.accessibility_description = text


func set_highlight_enabled(enabled: bool) -> void:
	if _highlight_enabled == enabled:
		return
	_highlight_enabled = enabled
	_update_highlight()


func _update_highlight() -> void:
	var highlighted: bool = _highlight_enabled and (_play_button.is_hovered() or _play_button.has_focus())
	z_index = 1 if highlighted else 0
	_face.position.y = -16.0 if highlighted else 0.0
	_face.modulate = Color.WHITE if highlighted or _playable or not _play_button.disabled else Color("#a3a6ab")
	if is_instance_valid(_outline):
		_outline.visible = highlighted


func _place(control: Control, bounds: Rect2) -> void:
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_face.add_child(control)
	control.position = bounds.position * FACE_SIZE
	control.size = bounds.size * FACE_SIZE


func _panel(bounds: Rect2, fill: Color, edge: Color = Color.TRANSPARENT, radius: int = 0) -> Panel:
	var panel := Panel.new()
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = edge
	style.set_border_width_all(2 if edge.a > 0.0 else 0)
	style.set_corner_radius_all(radius)
	panel.add_theme_stylebox_override("panel", style)
	_place(panel, bounds)
	return panel


func _texture(texture: Texture2D, bounds: Rect2, stretch: TextureRect.StretchMode) -> void:
	var image := TextureRect.new()
	image.texture = texture
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = stretch
	_place(image, bounds)


func _draw_fallback_art(card: CardDef, backdrop_id: String) -> void:
	var background: Texture2D = AssetRegistry.get_battleback(backdrop_id)
	if background != null:
		_texture(background, ART_WINDOW, TextureRect.STRETCH_KEEP_ASPECT_COVERED)
	var icon: Texture2D = AssetRegistry.get_card_texture(card)
	if icon != null:
		var bounds := Rect2(ART_WINDOW.get_center() - SKILL_ICON_SIZE * 0.5, SKILL_ICON_SIZE)
		_texture(icon, bounds, TextureRect.STRETCH_KEEP_ASPECT_CENTERED)


func _label(text: String, bounds: Rect2, font_size: int, color: Color, serif: bool = false, wrap: bool = false) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	if wrap:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.max_lines_visible = 3
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	if serif:
		label.add_theme_font_override("font", _serif)
	_place(label, bounds)
	return label


func _stat(caption: String, value: int, center_x: float) -> void:
	var center: Vector2 = Vector2(center_x, 472.0) / FRAME_VIEWBOX
	var chip: Vector2 = Vector2(66, 24) / FRAME_VIEWBOX
	_panel(Rect2(center - chip * 0.5, chip), Color("#16181a"), Color("#a48a5a"), 5)
	var caption_size := Vector2(28, 22) / FRAME_VIEWBOX
	var number_size := Vector2(30, 33) / FRAME_VIEWBOX
	var caption_center: Vector2 = center - Vector2(11.0 / FRAME_VIEWBOX.x, 0)
	var number_center: Vector2 = center + Vector2(12.0 / FRAME_VIEWBOX.x, 0)
	_label(caption, Rect2(caption_center - caption_size * 0.5, caption_size), 9, PARCHMENT)
	_label(str(value), Rect2(number_center - number_size * 0.5, number_size), 16, PARCHMENT, true)
