class_name NpcInteraction
extends Control

signal talk_requested()
signal attack_requested()
signal dismiss_requested()

var _npc_name: Label
var _talk: Button
var _attack: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hide()

	var shade: ColorRect = ColorRect.new()
	shade.color = Color(0.07, 0.09, 0.13, 0.63)
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var center: CenterContainer = CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size.x = 220.0
	center.add_child(panel)
	var options: VBoxContainer = VBoxContainer.new()
	options.add_theme_constant_override("separation", 8)
	panel.add_child(options)

	_npc_name = Label.new()
	_npc_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	options.add_child(_npc_name)

	_talk = Button.new()
	_talk.text = "Talk"
	_talk.pressed.connect(func() -> void: talk_requested.emit())
	options.add_child(_talk)

	_attack = Button.new()
	_attack.text = "Attack"
	_attack.pressed.connect(func() -> void: attack_requested.emit())
	options.add_child(_attack)

	var dismiss: Button = Button.new()
	dismiss.text = "Nevermind"
	dismiss.pressed.connect(func() -> void: dismiss_requested.emit())
	options.add_child(dismiss)


func show_npc(npc_name: String, can_attack: bool) -> void:
	_npc_name.text = npc_name
	_attack.disabled = not can_attack
	_attack.tooltip_text = "" if can_attack else "This NPC is unavailable for battle."
	show()
	_talk.grab_focus()
