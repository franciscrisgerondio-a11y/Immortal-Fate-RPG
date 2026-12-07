class_name StoryUi
extends RefCounted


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
	style.set_corner_radius_all(12)
	style.content_margin_left = padding
	style.content_margin_top = padding
	style.content_margin_right = padding
	style.content_margin_bottom = padding
	return style


static func menu_theme() -> Theme:
	var style: Theme = Theme.new()
	style.default_font_size = 26
	style.set_stylebox("normal", "Button", box(Color("#263a41"), Color("#58746d"), 12))
	style.set_stylebox("hover", "Button", box(Color("#38534e"), Color("#a0b396"), 12))
	style.set_stylebox("pressed", "Button", box(Color("#1d3035"), Color("#8db7a4"), 12))
	style.set_stylebox("disabled", "Button", box(Color("#222c32"), Color("#38484a"), 12))
	for state: String in ["normal", "hover", "pressed", "disabled"]:
		style.set_stylebox(state, "OptionButton", style.get_stylebox(state, "Button"))
	style.set_stylebox("normal", "LineEdit", box(Color("#101d24"), Color("#516c67"), 10))
	style.set_constant("v_separation", "PopupMenu", 10)
	return style


static func style_button(button: Button, attack: bool = false) -> void:
	var normal: Color = Color("#6c3335") if attack else Color("#29443f")
	var hover: Color = Color("#8b4244") if attack else Color("#3b5a50")
	var edge: Color = Color("#c28875") if attack else Color("#a8b996")
	button.custom_minimum_size.y = 58
	button.add_theme_font_size_override("font_size", 28)
	button.add_theme_stylebox_override("normal", box(normal, edge, 10))
	button.add_theme_stylebox_override("hover", box(hover, edge, 10))
	button.add_theme_stylebox_override("pressed", box(normal.darkened(0.2), edge, 10))
	button.add_theme_stylebox_override("disabled", box(Color("#252d33"), Color("#526069"), 10))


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
	var normal: StyleBoxTexture = asset_box("button_gold_normal", Vector4(12, 10, 12, 10), 10)
	var pressed: StyleBoxTexture = asset_box("button_gold_pressed", Vector4(12, 10, 12, 10), 10)
	if normal != null and pressed != null:
		var hover: StyleBoxTexture = normal.duplicate()
		hover.modulate_color = Color("#fff0c6")
		button.add_theme_stylebox_override("normal", normal)
		button.add_theme_stylebox_override("hover", hover)
		button.add_theme_stylebox_override("pressed", pressed)


static func portrait(parent: Control, tint: Color) -> PanelContainer:
	var frame: PanelContainer = PanelContainer.new()
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_theme_stylebox_override("panel", box(tint, Color("#98a18c"), 14))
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
