class_name StoryUi
extends RefCounted

const INK := Color("#10191a")
const PANEL := Color("#152322")
const PAPER := Color("#f3e6c8")
const MUTED := Color("#c2baa4")
const GOLD := Color("#e9bf77")
const BRASS := Color("#987541")
const JADE := Color("#a4d7b9")
const SHADE := Color("#0a1213b8")

static var _theme: Theme

static func bounds(control: Control, anchors: Vector4) -> void:
	control.anchor_left = anchors.x
	control.anchor_top = anchors.y
	control.anchor_right = anchors.z
	control.anchor_bottom = anchors.w


static func box(fill: Color, edge: Color, padding: int) -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = edge
	style.set_border_width_all(2)
	style.set_corner_radius_all(4)
	style.content_margin_left = padding
	style.content_margin_top = padding
	style.content_margin_right = padding
	style.content_margin_bottom = padding
	return style


static func menu_theme() -> Theme:
	if _theme != null:
		return _theme
	var style := Theme.new()
	_theme = style
	style.default_font_size = 26
	var body := SystemFont.new()
	body.font_names = PackedStringArray(["Segoe UI", "Noto Sans", "DejaVu Sans"])
	style.default_font = body
	var display := SystemFont.new()
	display.font_names = PackedStringArray(["Georgia", "Noto Serif", "Liberation Serif", "DejaVu Serif"])
	display.font_weight = 700
	style.set_type_variation("TianxuHeading", "Label")
	style.set_font("font", "TianxuHeading", display)
	style.set_color("font_color", "TianxuHeading", GOLD)
	style.set_type_variation("TianxuCaption", "Label")
	style.set_font_size("font_size", "TianxuCaption", 22)
	style.set_color("font_color", "TianxuCaption", MUTED)
	style.set_color("font_color", "Label", PAPER)
	style.set_color("default_color", "RichTextLabel", PAPER)
	style.set_color("font_color", "TooltipLabel", PAPER)
	var panel := box(PANEL, BRASS, 18)
	panel.shadow_size = 10
	panel.shadow_color = Color("#070d0e99")
	panel.shadow_offset = Vector2(0, 4)
	for type: String in ["Panel", "PanelContainer", "PopupPanel", "AcceptDialog", "ConfirmationDialog"]:
		style.set_stylebox("panel", type, panel)
	style.set_stylebox("panel", "TooltipPanel", box(INK, BRASS, 12))
	style.set_stylebox("panel", "PopupMenu", box(INK, BRASS, 10))
	style.set_stylebox("hover", "PopupMenu", box(Color("#304338"), BRASS, 6))
	style.set_color("font_color", "PopupMenu", PAPER)
	style.set_color("font_hover_color", "PopupMenu", Color.WHITE)
	style.set_constant("v_separation", "PopupMenu", 11)
	style.set_stylebox("normal", "LineEdit", box(Color("#0d1717"), Color("#62583f"), 10))
	style.set_stylebox("focus", "LineEdit", box(Color.TRANSPARENT, GOLD, 0))
	style.set_color("font_color", "LineEdit", PAPER)
	style.set_color("font_placeholder_color", "LineEdit", MUTED)
	style.set_color("caret_color", "LineEdit", GOLD)
	style.set_color("selection_color", "LineEdit", Color("#416453"))
	style.set_stylebox("normal", "TextEdit", box(INK, BRASS.darkened(0.25), 14))
	style.set_stylebox("read_only", "TextEdit", box(INK, BRASS.darkened(0.25), 14))
	style.set_color("font_color", "TextEdit", PAPER)
	style.set_color("font_readonly_color", "TextEdit", PAPER)
	var separator := StyleBoxLine.new()
	separator.color = BRASS
	separator.thickness = 2
	style.set_stylebox("separator", "HSeparator", separator)
	for type: String in ["VScrollBar", "HScrollBar"]:
		style.set_stylebox("scroll", type, box(INK, Color("#333327"), 5))
		style.set_stylebox("scroll_focus", type, box(INK, BRASS, 5))
		for state: String in ["grabber", "grabber_highlight", "grabber_pressed"]:
			style.set_stylebox(state, type, box(BRASS if state == "grabber" else GOLD, INK, 4))
	for type: String in ["Button", "OptionButton", "MenuButton"]:
		_button_theme(style, type, Color("#24352e"), BRASS.darkened(0.17))
	for variant: String in ["TianxuPrimary", "TianxuTab", "TianxuRoster", "TianxuDanger", "TianxuQuiet"]:
		style.set_type_variation(variant, "Button")
	_button_theme(style, "TianxuPrimary", Color("#674426"), GOLD)
	_button_theme(style, "TianxuTab", Color("#162622"), BRASS.darkened(0.26))
	_button_theme(style, "TianxuRoster", Color("#1d2c27"), BRASS.darkened(0.36))
	_button_theme(style, "TianxuDanger", Color("#58292b"), Color("#bd7972"))
	_button_theme(style, "TianxuQuiet", Color("#152120"), BRASS.darkened(0.38))
	for type: String in ["CheckBox", "CheckButton"]:
		style.set_stylebox("normal", type, box(Color.TRANSPARENT, Color.TRANSPARENT, 8))
		style.set_stylebox("hover", type, box(Color("#22352c"), BRASS, 8))
		style.set_stylebox("focus", type, box(Color.TRANSPARENT, GOLD, 0))
		style.set_color("font_color", type, PAPER)
		style.set_color("font_pressed_color", type, JADE)
	return style


static func _button_theme(style: Theme, type: String, fill: Color, edge: Color) -> void:
	style.set_stylebox("normal", type, box(fill, edge, 10))
	style.set_stylebox("hover", type, box(fill.lightened(0.14), GOLD, 10))
	style.set_stylebox("pressed", type, box(Color("#344f3e") if type == "TianxuTab" else fill.darkened(0.14), GOLD, 10))
	style.set_stylebox("hover_pressed", type, style.get_stylebox("pressed", type))
	style.set_stylebox("focus", type, box(Color.TRANSPARENT, GOLD.lightened(0.22), 0))
	style.set_stylebox("disabled", type, box(Color("#1b2623"), Color("#4e4937"), 10))
	for state: String in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
		style.set_color(state, type, PAPER)
	style.set_color("font_disabled_color", type, Color("#b1ab98"))
	style.set_constant("h_separation", type, 12)
	style.set_constant("icon_max_width", type, 44)


static func heading(parent: Control, value: String, font_size: int = 42) -> Label:
	var label := Label.new()
	label.text = value
	label.theme_type_variation = &"TianxuHeading"
	label.add_theme_font_size_override("font_size", font_size)
	parent.add_child(label)
	return label


static func caption(parent: Control, value: String) -> Label:
	var label := Label.new()
	label.text = value
	label.theme_type_variation = &"TianxuCaption"
	parent.add_child(label)
	return label


static func margins(padding: int) -> MarginContainer:
	var margin := MarginContainer.new()
	for side: String in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, padding)
	return margin


static func artwork(parent: Control, texture: Texture2D, cover: bool = false) -> TextureRect:
	var art := TextureRect.new()
	art.texture = texture
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED if cover else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	parent.add_child(art)
	return art


static func backdrop(parent: Control, scene_id: String, shadow_left: bool = false) -> void:
	var base := ColorRect.new()
	base.color = INK
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(base)
	base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var art := artwork(parent, AssetRegistry.get_battleback(scene_id), true)
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var gradient := Gradient.new()
	if shadow_left:
		gradient.colors = PackedColorArray([Color("#0b1416f5"), Color("#101c1cb0"), Color("#131d1f30")])
	else:
		gradient.colors = PackedColorArray([Color("#121a1baf"), Color("#111b1dc2"), Color("#0b1517f0")])
	gradient.offsets = PackedFloat32Array([0.0, 0.56, 1.0])
	var shade_texture := GradientTexture2D.new()
	shade_texture.gradient = gradient
	shade_texture.fill_to = Vector2.RIGHT if shadow_left else Vector2.DOWN
	var shade := artwork(parent, shade_texture)
	shade.stretch_mode = TextureRect.STRETCH_SCALE
	shade.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


static func framed(panel: PanelContainer, padding: int = 24, accent: Color = BRASS) -> void:
	var frame := box(Color("#142220f1"), accent, padding)
	frame.border_width_top = 3
	frame.shadow_color = Color("#070f10b8")
	frame.shadow_size = 12
	frame.shadow_offset = Vector2(0, 5)
	panel.add_theme_stylebox_override("panel", frame)


static func style_button(button: Button, attack: bool = false) -> void:
	button.theme = menu_theme()
	button.theme_type_variation = &"TianxuDanger" if attack else &"TianxuPrimary"
	button.custom_minimum_size.y = 58
	button.add_theme_font_size_override("font_size", 28)


static func asset_box(id: String, borders: Vector4, padding: int) -> StyleBoxTexture:
	var texture: Texture2D = AssetRegistry.get_texture("sprite_" + id)
	if texture == null:
		return null
	var style: StyleBoxTexture = StyleBoxTexture.new()
	style.texture = texture
	var margins: Array[float] = [borders.x, borders.y, borders.z, borders.w]
	for side: int in range(margins.size()):
		style.set_texture_margin(side, margins[side])
		style.set_content_margin(side, padding)
	return style


static func style_gold_button(button: Button) -> void:
	style_button(button)
	for state: String in ["normal", "hover", "pressed", "disabled"]:
		var art: StyleBoxTexture = asset_box("button_gold_" + state, Vector4(12, 10, 12, 10), 10)
		if art != null:
			button.add_theme_stylebox_override(state, art)


static func portrait(parent: Control, tint: Color) -> PanelContainer:
	var frame: PanelContainer = PanelContainer.new()
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_theme_stylebox_override("panel", box(tint, BRASS, 14))
	parent.add_child(frame)
	var content: VBoxContainer = VBoxContainer.new()
	content.name = "Content"
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_theme_constant_override("separation", 8)
	frame.add_child(content)

	var art: TextureRect = TextureRect.new()
	art.name = "PortraitArt"
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.size_flags_vertical = Control.SIZE_EXPAND_FILL
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	content.add_child(art)

	var caption: Label = Label.new()
	caption.name = "Caption"
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption.add_theme_color_override("font_color", Color("#f0dfc1"))
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	caption.add_theme_font_size_override("font_size", 27)
	content.add_child(caption)
	return frame


static func set_portrait(frame: PanelContainer, caption_text: String, texture: Texture2D) -> void:
	var art: TextureRect = frame.get_node("Content/PortraitArt")
	var caption: Label = frame.get_node("Content/Caption")
	art.texture = texture
	art.visible = texture != null
	caption.text = caption_text
