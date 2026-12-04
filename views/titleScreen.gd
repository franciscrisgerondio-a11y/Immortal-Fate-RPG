class_name TitleScreen
extends Control

signal new_game_requested()
signal continue_requested()

var _continue_button: Button = null


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var t: Theme = AssetRegistry.get_theme()
	if t != null:
		theme = t

	var bg: ColorRect = ColorRect.new()
	bg.color = Color(0.10, 0.11, 0.15, 1.0)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	center.add_child(vbox)

	var title_label: Label = Label.new()
	title_label.text = "Azure Sword Chronicle"
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title_label)

	var sub_label: Label = Label.new()
	sub_label.text = "Xianxia Cultivation RPG Skeleton"
	sub_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(sub_label)

	var new_btn: Button = Button.new()
	new_btn.text = "New Game"
	new_btn.pressed.connect(func() -> void: new_game_requested.emit())
	vbox.add_child(new_btn)

	_continue_button = Button.new()
	_continue_button.text = "Continue"
	_continue_button.pressed.connect(func() -> void: continue_requested.emit())
	vbox.add_child(_continue_button)

	refresh_save_state()


func refresh_save_state() -> void:
	if _continue_button != null:
		_continue_button.disabled = not SaveService.has_save()
