class_name TitleScreen
extends Control

signal new_game_requested()
signal continue_requested()

var _continue_button: Button = null
var _school_choice: OptionButton
var _preset_choice: OptionButton
var _preview_choice: OptionButton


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
	sub_label.text = "Cultivation Card RPG"
	sub_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(sub_label)

	var build_description: Label = Label.new()
	build_description.custom_minimum_size.x = 350
	build_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	build_description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	build_description.text = (
		"Playtest build\n"
		+ "Explore the cultivation world, build a deck from 12 schools, "
		+ "and challenge Tribulation guardians. Test Preview starts you in a later realm."
	)
	vbox.add_child(build_description)

	_school_choice = OptionButton.new()
	for school: String in SchoolCards.NAMES:
		_school_choice.add_item(school.capitalize())
		_school_choice.set_item_metadata(_school_choice.item_count - 1, school)
		if school == "sword":
			_school_choice.select(_school_choice.item_count - 1)
	vbox.add_child(_school_choice)
	_preset_choice = OptionButton.new()
	for preset: String in ["Balanced", "Vanguard", "Guardian", "Mystic"]:
		_preset_choice.add_item(preset)
	vbox.add_child(_preset_choice)
	_preview_choice = OptionButton.new()
	_preview_choice.add_item("Standard progression")
	for realm: RealmDef in WorldCatalog.build_realms():
		_preview_choice.add_item("Test preview · " + realm.display_name + " Late")
	vbox.add_child(_preview_choice)

	var new_btn: Button = Button.new()
	new_btn.text = "New Game"
	new_btn.pressed.connect(func() -> void: new_game_requested.emit())
	vbox.add_child(new_btn)

	_continue_button = Button.new()
	_continue_button.text = "Continue"
	_continue_button.pressed.connect(func() -> void: continue_requested.emit())
	vbox.add_child(_continue_button)

	refresh_save_state()


func selected_school() -> String:
	return str(_school_choice.get_selected_metadata())


func selected_preset() -> String:
	return _preset_choice.get_item_text(_preset_choice.selected)


func selected_preview_realm() -> int:
	return _preview_choice.selected - 1


func refresh_save_state() -> void:
	if _continue_button != null:
		_continue_button.disabled = not SaveService.has_save()
