class_name TitleScreen
extends Control

signal new_game_requested()
signal continue_requested()
signal arena_requested()
signal story_requested()
signal boss_duels_requested()
signal willowford_requested()

enum Page { MENU, STORY, PLAYTEST }

const PRESET_DESCRIPTIONS: Dictionary = {
	"Balanced": "Even stat investment",
	"Vanguard": "Higher attack for stronger hits",
	"Guardian": "More HP to sustain longer fights",
	"Mystic": "Faster Qi recovery for more card plays",
}

var _page: Page = Page.MENU
var _splash: TitleSplash
var _main: VBoxContainer
var _menu: VBoxContainer
var _setup: VBoxContainer
var _continue_button: Button
var _new_story_button: Button
var _playtest_button: Button
var _begin_button: Button
var _school_choice: OptionButton
var _preset_choice: OptionButton
var _preview_choice: OptionButton
var _appearance_choice: OptionButton
var _story_name: LineEdit
var _world_seed: LineEdit
var _setup_title: Label
var _school_caption: Label
var _build_caption: Label
var _story_fields: Array[Control] = []
var _playtest_fields: Array[Control] = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = StoryUi.menu_theme()
	_splash = TitleSplash.new()
	add_child(_splash)
	var column := Control.new()
	add_child(column)
	StoryUi.bounds(column, Vector4(0.068, 0.052, 0.402, 0.948))
	_build_main(column)
	_build_setup(column)
	present_main_menu()


func _build_main(column: Control) -> void:
	_main = _make_page(column)
	var title := VBoxContainer.new()
	title.add_theme_constant_override("separation", -8)
	_main.add_child(title)
	var nameplate: Label = StoryUi.heading(title, ChapterStory.TITLE.replace(" Oath", "\nOath"), 98)
	nameplate.add_theme_constant_override("line_spacing", -15)
	StoryUi.heading(title, "Immortal Fate RPG", 42).add_theme_color_override("font_color", StoryUi.PAPER)
	var rule := HSeparator.new()
	rule.custom_minimum_size.x = 160
	rule.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_main.add_child(rule)

	_menu = VBoxContainer.new()
	_menu.custom_minimum_size.x = 408
	_menu.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_menu.add_theme_constant_override("separation", 5)
	_main.add_child(_menu)
	_continue_button = _menu_item("Continue", func() -> void: continue_requested.emit())
	_new_story_button = _menu_item("New Game", func() -> void: _show_setup(Page.STORY))
	_menu_item("AI Arena", func() -> void: arena_requested.emit())
	_menu_item("Boss Duels", func() -> void: boss_duels_requested.emit())
	_playtest_button = _menu_item("Playtest", func() -> void: _show_setup(Page.PLAYTEST))
	_menu_item("Willowford Walk", func() -> void: willowford_requested.emit()).name = "WillowfordWalkButton"


func _make_page(column: Control) -> VBoxContainer:
	var page := VBoxContainer.new()
	page.alignment = BoxContainer.ALIGNMENT_CENTER
	page.add_theme_constant_override("separation", 23)
	column.add_child(page)
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return page


func _menu_item(caption: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = caption
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.custom_minimum_size.y = 59
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_override("font", theme.get_font("font", "TianxuHeading"))
	button.add_theme_font_size_override("font_size", 32)
	var base := StoryUi.box(Color.TRANSPARENT, Color.TRANSPARENT, 14)
	base.set_border_width_all(0)
	var selected: StyleBoxFlat = base.duplicate()
	selected.bg_color = Color("#3a3926b8")
	selected.border_color = StoryUi.GOLD
	selected.border_width_left = 4
	var focus: StyleBoxFlat = selected.duplicate()
	focus.bg_color = Color("#3a392660")
	button.add_theme_stylebox_override("normal", base)
	button.add_theme_stylebox_override("disabled", base)
	button.add_theme_stylebox_override("hover", selected)
	button.add_theme_stylebox_override("pressed", selected)
	button.add_theme_stylebox_override("focus", focus)
	button.pressed.connect(action)
	_menu.add_child(button)
	return button


func _build_setup(column: Control) -> void:
	_setup = _make_page(column)
	_setup.add_theme_constant_override("separation", 18)
	var back := Button.new()
	back.text = "‹  Main Menu"
	back.theme_type_variation = &"TianxuQuiet"
	back.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	back.pressed.connect(_leave_setup)
	_setup.add_child(back)
	_setup_title = StoryUi.heading(_setup, "", 71)
	_school_caption = StoryUi.caption(_setup, "")
	_setup.add_child(HSeparator.new())

	var choices := GridContainer.new()
	choices.columns = 2
	choices.add_theme_constant_override("h_separation", 30)
	choices.add_theme_constant_override("v_separation", 13)
	_setup.add_child(choices)
	_story_name = LineEdit.new()
	_story_name.placeholder_text = TianxuCast.DEFAULT_PLAYER_NAME
	_story_name.max_length = 24
	_story_name.custom_minimum_size.y = 52
	_story_fields.append_array(_add_choice(choices, "Name", _story_name))

	_school_choice = OptionButton.new()
	for school: String in SchoolCards.NAMES:
		_school_choice.add_item(school.capitalize())
		_school_choice.set_item_metadata(_school_choice.item_count - 1, school)
		if school == "sword":
			_school_choice.select(_school_choice.item_count - 1)
	_add_choice(choices, "School", _school_choice)
	_school_choice.item_selected.connect(func(_index: int) -> void: _refresh_preview())

	_preset_choice = OptionButton.new()
	for preset: String in PRESET_DESCRIPTIONS:
		_preset_choice.add_item(preset)
		_preset_choice.set_item_metadata(_preset_choice.item_count - 1, preset)
	_add_choice(choices, "Build", _preset_choice)
	_preset_choice.item_selected.connect(func(_index: int) -> void: _refresh_preview())

	_appearance_choice = OptionButton.new()
	for appearance: int in range(2):
		_appearance_choice.add_item("Male" if appearance == 0 else "Female")
		var portrait: Texture2D = AssetRegistry.sprite_preview(AssetRegistry.hero_sprite(appearance))
		if portrait != null:
			_appearance_choice.set_item_icon(appearance, portrait)
	_appearance_choice.add_theme_constant_override("icon_max_width", 36)
	_appearance_choice.get_popup().add_theme_constant_override("icon_max_width", 36)
	_story_fields.append_array(_add_choice(choices, "Appearance", _appearance_choice))
	_appearance_choice.item_selected.connect(func(_index: int) -> void: _refresh_preview())

	_world_seed = LineEdit.new()
	_world_seed.placeholder_text = "Random if blank"
	_world_seed.tooltip_text = "Changes encounter rolls. Every story uses the same map."
	_world_seed.max_length = 20
	_world_seed.custom_minimum_size.y = 52
	_story_fields.append_array(_add_choice(choices, "Encounter seed", _world_seed))

	_preview_choice = OptionButton.new()
	_preview_choice.add_item("Standard progression")
	for realm: RealmDef in WorldCatalog.build_realms():
		_preview_choice.add_item(realm.display_name + " Late")
	_playtest_fields.append_array(_add_choice(choices, "Starting stage", _preview_choice))
	_build_caption = StoryUi.caption(_setup, "")
	_begin_button = Button.new()
	StoryUi.style_gold_button(_begin_button)
	_begin_button.pressed.connect(func() -> void:
		if _page == Page.STORY:
			story_requested.emit()
		elif _page == Page.PLAYTEST:
			new_game_requested.emit()
	)
	_setup.add_child(_begin_button)


func _add_choice(grid: GridContainer, name_text: String, choice: Control) -> Array[Control]:
	var label: Label = StoryUi.caption(grid, name_text)
	choice.accessibility_name = name_text
	choice.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_child(choice)
	return [label, choice]


func _show_setup(page: Page) -> void:
	_page = page
	var story: bool = page == Page.STORY
	_main.hide()
	_setup.show()
	for field: Control in _story_fields:
		field.visible = story
	for field: Control in _playtest_fields:
		field.visible = not story
	_setup_title.text = "New Game" if story else "Playtest"
	_begin_button.text = "Begin Story" if story else "Begin Playtest"
	_refresh_preview()
	_school_choice.grab_focus()


func _refresh_preview() -> void:
	var school: String = selected_school()
	var story: bool = _page == Page.STORY
	var dominion: Array = TianxuWorld.DOMINIONS[school]
	_school_caption.text = "%s · Mentor %s" % [dominion[0], dominion[5]] if story else "Hamlet"
	_build_caption.text = PRESET_DESCRIPTIONS[selected_preset()]
	_splash.show_setup(story_appearance() if story else 0, school, story)


func _leave_setup() -> void:
	var previous_page: Page = _page
	present_main_menu()
	if previous_page == Page.PLAYTEST:
		_playtest_button.grab_focus()
	else:
		_new_story_button.grab_focus()


func present_main_menu() -> void:
	_page = Page.MENU
	_setup.hide()
	_main.show()
	_splash.show_cast()
	show()
	refresh_save_state()
	var entry: Button = _new_story_button if _continue_button.disabled else _continue_button
	entry.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and _page != Page.MENU and event.is_action_pressed("ui_cancel"):
		_leave_setup()
		get_viewport().set_input_as_handled()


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
	_continue_button.disabled = not SaveService.has_save()
