class_name BossDuelsScreen
extends Control

signal closed()

const FINAL_NAMES: Array[String] = ["Ravak's Shade", "Eleven Lantern Avatar", "Ravak, the Myriad Beast God"]
const FINAL_RESULTS: Array[String] = ["The Last Lantern", "The Beast Throne", "The Sovereign"]

var _saved: PlayerProfile = PlayerProfile.new()
var _has_campaign: bool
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
var _trial: bool
var _battle: BattleController
var _realms: Array[RealmDef] = WorldCatalog.build_realms()


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = StoryUi.menu_theme()
	_has_campaign = SaveService.load_game(_saved) and _saved.is_campaign()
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
	_show_roster(false)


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


func _preview_boss(enemy: EnemyGenome, available: bool) -> void:
	_boss_portrait.texture = AssetRegistry.sprite_preview(enemy.asset_id)
	var backdrop: String = BattleBackdrops.HARVEST_GATE if enemy.display_name in FINAL_NAMES else BattleBackdrops.for_boss(enemy)
	_boss_scene.texture = AssetRegistry.get_battleback(backdrop)
	_boss_realm.text = _realms[enemy.realm].display_name
	_boss_name.text = enemy.display_name
	_boss_status.text = "Available in Trial" if _trial else ("Rematch unlocked" if available else "Locked in the campaign")
	_boss_status.add_theme_color_override("font_color", StoryUi.JADE if available else StoryUi.MUTED)


func _show_roster(trial: bool) -> void:
	_trial = trial
	_rematches.set_pressed_no_signal(not trial)
	_trials.set_pressed_no_signal(trial)
	_roster_scroll.scroll_vertical = 0
	for child: Node in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	var info: Label = Label.new()
	info.text = "Every boss is available. Trial uses a realm-matched starter deck." if trial else "Defeat a boss in the campaign and save to unlock its rematch."
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.theme_type_variation = &"TianxuCaption"
	_list.add_child(info)
	var flags: Dictionary = _saved.campaign.get("story_flags", {})
	var clears: Dictionary = _saved.campaign.get("clears", {})
	for index: int in range(TianxuWorld.ECHOES.size()):
		var boss_profile: PlayerProfile = PlayerProfile.new()
		boss_profile.realm = index
		boss_profile.main_school = _saved.main_school if _has_campaign else "sword"
		_add_boss(TianxuWorld.echo(boss_profile), bool(flags.get("echo_%d" % (index + 1), false)))
	for zone: int in range(TianxuWorld.MAW_NAMES.size() - 1):
		_add_boss(TianxuWorld.hunt_enemy(zone, 10, 0), int(clears.get("%d:10" % zone, 0)) > 0)
	for index: int in range(FINAL_NAMES.size()):
		var enemy: EnemyGenome = TianxuWorld.hunt_enemy(8, 10, 0)
		enemy.display_name = FINAL_NAMES[index]
		enemy.asset_id = "lantern_avatar" if index == 1 else "ravak"
		if index == 1:
			enemy.main_school = "blade"
			enemy.schools = ["blade", "spear", "fist"]
			enemy.deck = RealmPreview.make_deck("blade", enemy.realm, "spear")
			enemy.deck[0] = "fist_a1"
			enemy.deck[2] = "fist_a2"
		_add_boss(enemy, _saved.campaign.get("result") == FINAL_RESULTS[index] or SaveService.has_boss_unlock(FINAL_RESULTS[index]))


func _add_boss(enemy: EnemyGenome, unlocked: bool) -> void:
	var available: bool = _trial or unlocked
	var caption: String = "%s  ·  %s" % [enemy.display_name, _realms[enemy.realm].display_name]
	var button: Button = _button(_list, caption if available else caption + "  ·  Locked", func() -> void: _start_duel(enemy))
	button.disabled = not available
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.theme_type_variation = &"TianxuRoster"
	button.custom_minimum_size.y = 64
	button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	button.icon = AssetRegistry.sprite_preview(enemy.asset_id)
	button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	button.mouse_entered.connect(_preview_boss.bind(enemy, available))
	button.focus_entered.connect(_preview_boss.bind(enemy, available))
	if _list.get_child_count() == 2:
		_preview_boss(enemy, available)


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
		profile.realm = enemy.realm
		profile.stage = enemy.stage
		profile.main_school = _saved.main_school if _has_campaign else "sword"
		profile.schools = [profile.main_school]
		profile.deck = RealmPreview.make_deck(profile.main_school, profile.realm)
	else:
		profile.from_dict(_saved.to_dict())
		profile.campaign = {}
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
	if enemy.display_name == FINAL_NAMES[2]:
		var battle: BattleController = _battle
		battle.battle_completed.connect(func(won: bool, _summary: String, _tribulation: bool, _flag: String) -> void:
			if won and _battle == battle:
				var phase: EnemyGenome = TianxuWorld.hunt_enemy(8, 10, 2)
				phase.display_name = "Ravak, Unbound"
				phase.asset_id = "ravak"
				phase.starting_hp_fraction = 0.60
				var hp: int = maxi(1, int(battle._state.combatants[0]["hp"]))
				_start_duel.call_deferred(phase, hp, enemy)
		)
	var is_final: bool = opener != null or enemy.display_name in FINAL_NAMES
	var backdrop: String = BattleBackdrops.HARVEST_GATE if is_final else BattleBackdrops.for_boss(enemy)
	_battle.start_battle(enemy, "", false, backdrop)


func _leave_duel() -> void:
	if _battle != null:
		_battle._screen.hide()
		_battle.queue_free()
		_battle = null
	_setup.show()
