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
	shade.color = Color("#0b151bd9")
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_npc_name = StoryUi.portrait(self, Vector4(0.42, 0.12, 0.83, 0.88), Color("#304650"))
	var options: VBoxContainer = VBoxContainer.new()
	options.add_theme_constant_override("separation", 16)
	add_child(options)
	StoryUi.bounds(options, Vector4(0.13, 0.38, 0.35, 0.38))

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
	dismiss.pressed.connect(func() -> void: dismiss_requested.emit())
	options.add_child(dismiss)


func show_npc(npc_name: String, can_attack: bool, art: Texture2D = null) -> void:
	StoryUi.set_portrait_art(_npc_name, art)
	_npc_name.text = npc_name
	_attack.disabled = not can_attack
	_attack.tooltip_text = "" if can_attack else "This NPC is unavailable for battle."
	show()
	_talk.grab_focus()
