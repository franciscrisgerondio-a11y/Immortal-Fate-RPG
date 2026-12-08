class_name BossDuelsScreen
extends Control

signal closed()

const FINAL_RESULTS: Array[String] = ["defy", "bind", "obey"]
const DeckEditor = preload("res://views/exhibitionDeckEditor.gd")

var _saved: PlayerProfile = PlayerProfile.new()
var _has_campaign: bool
var _saved_deck_valid: bool
var _setup: MarginContainer
var _list: VBoxContainer
var _roster_scroll: ScrollContainer
var _rematches: Button
var _trials: Button
var _boss_portrait: TextureRect
var _boss_scene: TextureRect
var _boss_name: Label
var _boss_realm: Label
var _boss_status: Label
var _trial_settings: HBoxContainer
var _trial_school: OptionButton
var _trial_realm: OptionButton
var _loadout: Label
var _edit_deck: Button
var _start: Button
var _selected_boss: EnemyGenome
var _roster_group: ButtonGroup
var _custom_decks: Dictionary = {}
var _deck_editor: DeckEditor
var _trial: bool
var _battle: BattleController
var _realms: Array[RealmDef] = WorldCatalog.build_realms()


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = StoryUi.menu_theme()
	_has_campaign = SaveService.load_game(_saved) and _saved.is_campaign()
	_saved_deck_valid = _has_campaign and DeckRules.validate(_saved.deck, _saved.realm, CardDatabase.get_all_cards())["ok"]
	StoryUi.backdrop(self, "BB03-08")
	_setup = StoryUi.margins(54)
	add_child(_setup)
	_setup.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var layout: VBoxContainer = VBoxContainer.new()
	layout.add_theme_constant_override("separation", 22)
	_setup.add_child(layout)
	var header := HBoxContainer.new()
	layout.add_child(header)
	var heading := StoryUi.heading(header, "Boss Duels", 64)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var back := _button(header, "Back to Title", func() -> void: closed.emit())
	back.theme_type_variation = &"TianxuQuiet"
	back.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var tabs: HBoxContainer = HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 12)
	layout.add_child(tabs)
	_rematches = _button(tabs, "Campaign Rematches", func() -> void: _show_roster(false))
	_trials = _button(tabs, "Trial · All Bosses", func() -> void: _show_roster(true))
	for tab: Button in [_rematches, _trials]:
		tab.theme_type_variation = &"TianxuTab"
		tab.toggle_mode = true
	_build_trial_settings(layout)
	var roster_layout := HBoxContainer.new()
	roster_layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	roster_layout.add_theme_constant_override("separation", 24)
	layout.add_child(roster_layout)
	var roster := PanelContainer.new()
	StoryUi.framed(roster, 18)
	roster.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	roster.size_flags_stretch_ratio = 1.15
	roster_layout.add_child(roster)
	_roster_scroll = ScrollContainer.new()
	_roster_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_roster_scroll.follow_focus = true
	roster.add_child(_roster_scroll)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 8)
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_roster_scroll.add_child(_list)
	_build_boss_preview(roster_layout)
	_deck_editor = DeckEditor.new()
	add_child(_deck_editor)
	_show_roster(false)


func _build_trial_settings(parent: VBoxContainer) -> void:
	_trial_settings = HBoxContainer.new()
	_trial_settings.add_theme_constant_override("separation", 14)
	parent.add_child(_trial_settings)
	StoryUi.caption(_trial_settings, "Main School").size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_trial_school = OptionButton.new()
	var default_school: String = _saved.main_school if _has_campaign else "sword"
	for school: String in SchoolCards.NAMES:
		_trial_school.add_item(school.capitalize())
		if school == default_school:
			_trial_school.select(_trial_school.item_count - 1)
	_trial_settings.add_child(_trial_school)
	StoryUi.caption(_trial_settings, "Your Realm").size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_trial_realm = OptionButton.new()
	_trial_realm.add_item("Match Boss")
	for realm: RealmDef in _realms:
		_trial_realm.add_item(realm.display_name)
	_trial_settings.add_child(_trial_realm)
	_trial_school.item_selected.connect(func(_index: int) -> void: _refresh_loadout())
	_trial_realm.item_selected.connect(func(_index: int) -> void: _refresh_loadout())


func _build_boss_preview(parent: HBoxContainer) -> void:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	StoryUi.framed(panel, 20)
	parent.add_child(panel)
	var dossier := VBoxContainer.new()
	dossier.add_theme_constant_override("separation", 10)
	panel.add_child(dossier)
	var illustration := Control.new()
	illustration.clip_contents = true
	illustration.size_flags_vertical = Control.SIZE_EXPAND_FILL
	illustration.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dossier.add_child(illustration)
	_boss_scene = StoryUi.artwork(illustration, null, true)
	_boss_scene.modulate = Color("#a0a6a0")
	_boss_scene.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_boss_portrait = StoryUi.artwork(illustration, null)
	StoryUi.bounds(_boss_portrait, Vector4(0.10, 0.07, 0.90, 0.96))
	_boss_realm = StoryUi.caption(dossier, "")
	_boss_name = StoryUi.heading(dossier, "", 42)
	_boss_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_boss_status = StoryUi.caption(dossier, "")
	_loadout = StoryUi.caption(dossier, "")
	_loadout.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 12)
	dossier.add_child(actions)
	_edit_deck = _button(actions, "Edit Deck", _open_deck_editor)
	_edit_deck.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_start = _button(actions, "Start Duel", func() -> void:
		if _selected_boss != null:
			_start_duel(_selected_boss)
	)
	_start.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	StoryUi.style_gold_button(_start)


func _chapter_index(enemy: EnemyGenome) -> int:
	if enemy.id.begins_with("final_ravak_"):
		return 8
	if enemy.id.begins_with("tribulation_"):
		return clampi(enemy.id.get_slice("_", 1).to_int() - 1, 0, 7)
	return -1


func _boss_label(enemy: EnemyGenome) -> String:
	if enemy.id.begins_with("final_ravak_"):
		return "%s · %s" % [enemy.display_name, enemy.id.get_slice("_", 2).capitalize()]
	return enemy.display_name


func _boss_context(enemy: EnemyGenome) -> String:
	var chapter: int = _chapter_index(enemy)
	if chapter >= 0:
		return "Chapter %d · %s" % [chapter + 1, _realms[chapter].display_name]
	return _realms[enemy.realm].display_name


func _locked_label(enemy: EnemyGenome) -> String:
	var chapter: int = _chapter_index(enemy)
	return "Chapter %d opponent" % (chapter + 1) if chapter >= 0 else "Unencountered Depth Lord"


func _preview_boss(enemy: EnemyGenome, available: bool) -> void:
	_boss_portrait.texture = AssetRegistry.sprite_preview(enemy.asset_id) if available else null
	var backdrop: String = BattleBackdrops.for_boss(enemy) if available else BattleBackdrops.TRIBULATION
	_boss_scene.texture = AssetRegistry.get_battleback(backdrop)
	_boss_realm.text = _boss_context(enemy)
	_boss_name.text = _boss_label(enemy) if available else _locked_label(enemy)
	_boss_status.text = "Available in Trial" if _trial else ("Rematch unlocked" if available else "Locked in the campaign")
	_boss_status.add_theme_color_override("font_color", StoryUi.JADE if available else StoryUi.MUTED)


func _show_roster(trial: bool) -> void:
	_trial = trial
	_trial_settings.visible = trial
	_selected_boss = null
	_roster_group = ButtonGroup.new()
	_rematches.set_pressed_no_signal(not trial)
	_trials.set_pressed_no_signal(trial)
	_roster_scroll.scroll_vertical = 0
	for child: Node in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	var info: Label = Label.new()
	info.text = "Choose a boss for your trial." if trial else "Defeat a boss in the campaign and save to unlock its rematch."
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.theme_type_variation = &"TianxuCaption"
	_list.add_child(info)
	var clears: Dictionary = _saved.campaign.get("clears", {})
	for index: int in range(TianxuWorld.ECHOES.size()):
		var boss_profile: PlayerProfile = PlayerProfile.new()
		boss_profile.realm = index
		boss_profile.main_school = _saved.main_school if _has_campaign else "sword"
		_add_boss(TianxuWorld.echo(boss_profile), _has_campaign and ChapterProgress.chapter_completed(_saved, index))
	for zone: int in range(TianxuWorld.MAW_NAMES.size() - 1):
		_add_boss(TianxuWorld.hunt_enemy(zone, 10, 0), int(clears.get("%d:10" % zone, 0)) > 0)
	for ending: String in FINAL_RESULTS:
		var enemy: EnemyGenome = TianxuWorld.final_enemy(ending)
		var result: String = ChapterProgress.ending_id(str(_saved.campaign.get("result", "")))
		_add_boss(enemy, result == ending or SaveService.has_boss_unlock(ending))
	_refresh_loadout()


func _add_boss(enemy: EnemyGenome, unlocked: bool) -> void:
	var available: bool = _trial or unlocked
	var shown_name: String = _boss_label(enemy) if available else _locked_label(enemy)
	var caption: String = "%s  ·  %s" % [shown_name, _boss_context(enemy)]
	var button: Button = _button(_list, caption if available else caption + "  ·  Locked", _select_boss.bind(enemy))
	button.disabled = not available
	button.toggle_mode = true
	button.button_group = _roster_group
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.theme_type_variation = &"TianxuRoster"
	button.custom_minimum_size.y = 64
	button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	button.icon = AssetRegistry.sprite_preview(enemy.asset_id) if available else null
	button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if available and _selected_boss == null:
		button.set_pressed_no_signal(true)
		_select_boss(enemy)
	elif _list.get_child_count() == 2:
		_preview_boss(enemy, available)


func _select_boss(enemy: EnemyGenome) -> void:
	_selected_boss = enemy
	_preview_boss(enemy, true)
	_refresh_loadout()


func _duel_school() -> String:
	return _trial_school.get_item_text(_trial_school.selected).to_lower() if _trial else _saved.main_school


func _duel_realm(enemy: EnemyGenome) -> int:
	if not _trial:
		return _saved.realm
	return enemy.realm if _trial_realm.selected == 0 else _trial_realm.selected - 1


func _deck_key(school: String, realm: int) -> String:
	return "%s:%s:%d" % ["trial" if _trial else "rematch", school, realm]


func _default_deck(school: String, realm: int) -> Array[String]:
	return _saved.deck.duplicate() if not _trial and _saved_deck_valid else RealmPreview.make_deck(school, realm)


func _duel_deck(school: String, realm: int) -> Array[String]:
	var key: String = _deck_key(school, realm)
	if _custom_decks.has(key):
		var deck: Array[String] = _custom_decks[key]
		return deck.duplicate()
	return _default_deck(school, realm)


func _refresh_loadout() -> void:
	_edit_deck.disabled = _selected_boss == null
	_start.disabled = _selected_boss == null
	_loadout.text = ""
	if _selected_boss == null:
		return
	var school: String = _duel_school()
	var realm: int = _duel_realm(_selected_boss)
	var deck_name: String = "Saved Deck" if not _trial and _saved_deck_valid else "School Preset"
	if _custom_decks.has(_deck_key(school, realm)):
		deck_name = "Custom Deck"
	_loadout.text = "%s · %s · %s" % [deck_name, school.capitalize(), _realms[realm].display_name]


func _open_deck_editor() -> void:
	if _selected_boss == null:
		return
	var school: String = _duel_school()
	var realm: int = _duel_realm(_selected_boss)
	var key: String = _deck_key(school, realm)
	var caption: String = "Duel Deck · %s · %s" % [school.capitalize(), _realms[realm].display_name]
	_deck_editor.open_deck(caption, realm, _duel_deck(school, realm), _default_deck(school, realm),
		func(deck: Array[String]) -> void:
			_custom_decks[key] = deck
			_refresh_loadout()
	)


func _button(parent: Container, caption: String, action: Callable) -> Button:
	var button: Button = Button.new()
	button.text = caption
	button.pressed.connect(action)
	parent.add_child(button)
	return button


func _start_duel(enemy: EnemyGenome, previous_hp: int = 0, opener: EnemyGenome = null) -> void:
	_leave_duel()
	_setup.hide()
	var profile: PlayerProfile = PlayerProfile.new()
	profile.create_default()
	if _trial:
		profile.realm = _duel_realm(enemy)
		profile.stage = enemy.stage if _trial_realm.selected == 0 else 0
		profile.main_school = _duel_school()
		profile.schools = [profile.main_school]
	else:
		profile.from_dict(_saved.to_dict())
		profile.campaign = {}
	profile.deck = _duel_deck(profile.main_school, profile.realm)
	profile.hp = previous_hp if previous_hp > 0 else profile.get_max_hp()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = Config.DEFAULT_GAME_SEED
	var screen: BattleScreen = BattleScreen.new()
	_battle = BattleController.new()
	add_child(_battle)
	_battle.add_child(screen)
	_battle.setup(screen, profile, null, _realms, rng)
	screen.configure_arena(false, "Back to Boss Duels")
	screen.set_location("Boss Trial" if _trial else "Campaign Rematch")
	screen.arena_back_requested.connect(_leave_duel)
	var rematch_enemy: EnemyGenome = opener if opener != null else enemy
	screen.rematch_requested.connect(func() -> void: _start_duel(rematch_enemy))
	_battle.configure_arena("You", "Minimax", false, true)
	if enemy.id == "final_ravak_defy":
		var battle: BattleController = _battle
		battle.battle_completed.connect(func(won: bool, _summary: String, _tribulation: bool, _flag: String) -> void:
			if won and _battle == battle:
				var phase: EnemyGenome = TianxuWorld.final_enemy("defy", 2)
				var hp: int = maxi(1, int(battle._state.combatants[0]["hp"]))
				_start_duel.call_deferred(phase, hp, enemy)
		)
	var backdrop: String = BattleBackdrops.for_boss(enemy)
	_battle.start_battle(enemy, "", false, backdrop)


func _leave_duel() -> void:
	if _battle != null:
		_battle._screen.hide()
		_battle.queue_free()
		_battle = null
	_setup.show()
