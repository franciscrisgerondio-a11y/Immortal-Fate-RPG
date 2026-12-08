class_name NpcInteraction
extends Control

signal talk_requested()
signal attack_requested()
signal dismiss_requested()

var _portrait: PanelContainer
var _talk: Button
var _attack: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = StoryUi.menu_theme()
	hide()

	var shade: ColorRect = ColorRect.new()
	shade.color = StoryUi.SHADE
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var center: CenterContainer = CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel: PanelContainer = PanelContainer.new()
	StoryUi.framed(panel, 26)
	center.add_child(panel)
	var content: HBoxContainer = HBoxContainer.new()
	content.add_theme_constant_override("separation", 22)
	panel.add_child(content)

	var options: VBoxContainer = VBoxContainer.new()
	options.alignment = BoxContainer.ALIGNMENT_CENTER
	options.custom_minimum_size.x = 260
	options.add_theme_constant_override("separation", 10)
	content.add_child(options)

	_talk = Button.new()
	_talk.text = "Talk"
	StoryUi.style_button(_talk)
	_talk.pressed.connect(func() -> void: talk_requested.emit())
	options.add_child(_talk)

	_attack = Button.new()
	_attack.text = "Attack"
	StoryUi.style_button(_attack, true)
	_attack.pressed.connect(func() -> void: attack_requested.emit())
	options.add_child(_attack)

	var dismiss: Button = Button.new()
	dismiss.text = "Nevermind"
	StoryUi.style_button(dismiss)
	dismiss.theme_type_variation = &"TianxuQuiet"
	dismiss.pressed.connect(func() -> void: dismiss_requested.emit())
	options.add_child(dismiss)

	_portrait = StoryUi.portrait(content, Color("#182e27"))
	_portrait.size_flags_vertical = Control.SIZE_SHRINK_CENTER


func show_npc(npc_name: String, can_attack: bool, art: Texture2D = null) -> void:
	StoryUi.set_portrait(_portrait, npc_name, art)
	_portrait.custom_minimum_size = Vector2(324, 350 if art != null else 0)
	_attack.disabled = not can_attack
	_attack.tooltip_text = "" if can_attack else "This NPC is unavailable for battle."
	show()
	_talk.grab_focus()
