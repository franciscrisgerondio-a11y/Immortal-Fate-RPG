class_name TitleScreen
extends Control

signal new_game_requested()
signal continue_requested()
signal arena_requested()
signal story_requested()
signal boss_duels_requested()

const PRESET_DESCRIPTIONS: Dictionary = {
	"Balanced": "Even stat investment",
	"Vanguard": "Higher attack for stronger hits",
	"Guardian": "More HP to sustain longer fights",
	"Mystic": "Faster Qi recovery for more card plays",
}

var _continue_button: Button = null
var _school_choice: OptionButton
var _preset_choice: OptionButton
var _preview_choice: OptionButton
var _appearance_choice: OptionButton
var _story_name: LineEdit
var _world_seed: LineEdit


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = StoryUi.menu_theme()

	var bg: ColorRect = ColorRect.new()
	bg.color = Color(0.10, 0.11, 0.15, 1.0)
	add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var center: CenterContainer = CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var panel: PanelContainer = PanelContainer.new()
	center.add_child(panel)
	panel.add_theme_stylebox_override("panel", StoryUi.box(Color("#18262e"), Color("#516c67"), 2))
	var padding: MarginContainer = MarginContainer.new()
	for side: String in ["top", "bottom", "left", "right"]:
		padding.add_theme_constant_override("margin_" + side, 42)
	panel.add_child(padding)
	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.custom_minimum_size.x = 900
	vbox.add_theme_constant_override("separation", 20)
	padding.add_child(vbox)

	var title_label: Label = Label.new()
	title_label.text = "The Twelve Lanterns of Tianxu"
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 50)
	vbox.add_child(title_label)

	var sub_label: Label = Label.new()
	sub_label.text = "Cultivation Card RPG"
	sub_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(sub_label)

	var build_description: Label = Label.new()
	build_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	build_description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	build_description.text = (
		"Before the Harvest Bell rings, master a school and decide the fate of the Twelve Lanterns."
	)
	vbox.add_child(build_description)

	var choices: GridContainer = GridContainer.new()
	choices.columns = 2
	choices.add_theme_constant_override("h_separation", 30)
	choices.add_theme_constant_override("v_separation", 12)
	vbox.add_child(choices)
	var name_label: Label = Label.new()
	name_label.text = "Name"
	choices.add_child(name_label)
	_story_name = LineEdit.new()
	_story_name.placeholder_text = "Lantern"
	_story_name.max_length = 24
	_story_name.custom_minimum_size.y = 52
	_story_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	choices.add_child(_story_name)
	var seed_label: Label = Label.new()
	seed_label.text = "Encounter seed"
	choices.add_child(seed_label)
	_world_seed = LineEdit.new()
	_world_seed.placeholder_text = "Random if blank"
	_world_seed.tooltip_text = "Changes encounter rolls. Every story uses the same map."
	_world_seed.max_length = 20
	_world_seed.custom_minimum_size.y = 52
	_world_seed.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	choices.add_child(_world_seed)
	_school_choice = OptionButton.new()
	for school: String in SchoolCards.NAMES:
		_school_choice.add_item(school.capitalize())
		_school_choice.set_item_metadata(_school_choice.item_count - 1, school)
		if school == "sword":
			_school_choice.select(_school_choice.item_count - 1)
	_add_choice(choices, "School", _school_choice)
	_preset_choice = OptionButton.new()
	for preset: String in PRESET_DESCRIPTIONS:
		_preset_choice.add_item("%s  |  %s" % [preset, PRESET_DESCRIPTIONS[preset]])
		_preset_choice.set_item_metadata(_preset_choice.item_count - 1, preset)
	_add_choice(choices, "Build", _preset_choice)
	_appearance_choice = OptionButton.new()
	for appearance: int in range(2):
		_appearance_choice.add_item("Male" if appearance == 0 else "Female")
		var portrait: Texture2D = AssetRegistry.sprite_preview(AssetRegistry.hero_sprite(appearance))
		if portrait != null:
			_appearance_choice.set_item_icon(appearance, portrait)
	_appearance_choice.add_theme_constant_override("icon_max_width", 36)
	_appearance_choice.get_popup().add_theme_constant_override("icon_max_width", 36)
	_add_choice(choices, "Appearance", _appearance_choice)
	_preview_choice = OptionButton.new()
	_preview_choice.add_item("Standard progression")
	for realm: RealmDef in WorldCatalog.build_realms():
		_preview_choice.add_item("Test preview · " + realm.display_name + " Late")
	_add_choice(choices, "Playtest", _preview_choice)

	var actions: HBoxContainer = HBoxContainer.new()
	vbox.add_child(actions)
	actions.add_theme_constant_override("separation", 12)
	var new_btn: Button = Button.new()
	new_btn.text = "New Story"
	new_btn.pressed.connect(func() -> void: story_requested.emit())
	new_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	actions.add_child(new_btn)

	_continue_button = Button.new()
	_continue_button.text = "Continue"
	_continue_button.pressed.connect(func() -> void: continue_requested.emit())
	_continue_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	actions.add_child(_continue_button)

	var arena: Button = Button.new()
	arena.text = "AI Arena"
	arena.pressed.connect(func() -> void: arena_requested.emit())
	arena.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	actions.add_child(arena)
	var preview: Button = Button.new()
	preview.text = "Playtest"
	preview.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preview.pressed.connect(func() -> void: new_game_requested.emit())
	actions.add_child(preview)

	var bosses: Button = Button.new()
	bosses.text = "Boss Duels"
	bosses.pressed.connect(func() -> void: boss_duels_requested.emit())
	vbox.add_child(bosses)

	refresh_save_state()


func _add_choice(grid: GridContainer, name_text: String, choice: OptionButton) -> void:
	var label: Label = Label.new()
	label.text = name_text
	grid.add_child(label)
	choice.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_child(choice)


func story_name() -> String:
	return _story_name.text


func story_appearance() -> int:
	return _appearance_choice.selected


func selected_school() -> String:
	return str(_school_choice.get_selected_metadata())


func selected_preset() -> String:
	return str(_preset_choice.get_selected_metadata())


func selected_preview_realm() -> int:
	return _preview_choice.selected - 1


func refresh_save_state() -> void:
	if _continue_button != null:
		_continue_button.disabled = not SaveService.has_save()
