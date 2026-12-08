class_name MawRegionCard
extends Button

static var _lock: Texture2D


func configure(zone: int, title: String, restriction: String, selected: bool) -> void:
	name = "MawRegion%d" % zone
	theme_type_variation = &"TianxuRoster"
	toggle_mode = true
	disabled = not restriction.is_empty()
	set_pressed_no_signal(selected)
	tooltip_text = title if not disabled else "%s · %s" % [title, restriction]
	custom_minimum_size = Vector2(164, 194)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	focus_mode = Control.FOCUS_NONE if disabled else Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_ARROW if disabled else Control.CURSOR_POINTING_HAND
	var contents := VBoxContainer.new()
	contents.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(contents)
	contents.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_KEEP_SIZE)
	contents.offset_left = 8
	contents.offset_right = -8
	contents.offset_top = 8
	contents.offset_bottom = -8
	contents.add_theme_constant_override("separation", 4)

	var preview := TextureRect.new()
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview.size_flags_vertical = Control.SIZE_EXPAND_FILL
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	preview.texture = load("res://assets/ui/maw_previews/zone-%d.png" % (zone + 1))
	contents.add_child(preview)
	if disabled:
		var shade := ColorRect.new()
		shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		shade.color = Color(0.025, 0.035, 0.035, 0.65)
		preview.add_child(shade)
		shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var icon := TextureRect.new()
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.texture = _lock_texture()
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		shade.add_child(icon)
		icon.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		icon.offset_left = -20
		icon.offset_top = -20
		icon.offset_right = 20
		icon.offset_bottom = 20

	var caption := _caption(contents, title, 22)
	caption.add_theme_color_override("font_color", StoryUi.GOLD if selected else StoryUi.PAPER)
	var detail := _caption(contents, restriction if disabled else ("Selected" if selected else ""), 18)
	detail.add_theme_color_override("font_color", StoryUi.PAPER.darkened(0.28) if disabled else StoryUi.JADE)


func _caption(parent: Container, value: String, font_size: int) -> Label:
	var label := Label.new()
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	parent.add_child(label)
	return label


static func _lock_texture() -> Texture2D:
	if _lock == null:
		var bitmap := Image.create_empty(18, 20, false, Image.FORMAT_RGBA8)
		bitmap.fill(Color.TRANSPARENT)
		bitmap.fill_rect(Rect2i(3, 0, 12, 14), StoryUi.INK)
		bitmap.fill_rect(Rect2i(5, 2, 8, 11), StoryUi.GOLD)
		bitmap.fill_rect(Rect2i(7, 4, 4, 8), Color.TRANSPARENT)
		bitmap.fill_rect(Rect2i(0, 8, 18, 12), StoryUi.INK)
		bitmap.fill_rect(Rect2i(2, 10, 14, 8), StoryUi.GOLD)
		bitmap.fill_rect(Rect2i(8, 12, 2, 4), StoryUi.INK)
		_lock = ImageTexture.create_from_image(bitmap)
	return _lock
