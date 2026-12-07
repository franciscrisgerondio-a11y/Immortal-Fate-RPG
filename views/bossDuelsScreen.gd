class_name BossDuelsScreen
extends Control

signal closed()

const FINAL_NAMES: Array[String] = ["Ravak's Shade", "Eleven Lantern Avatar", "Ravak, the Myriad Beast God"]
const FINAL_RESULTS: Array[String] = ["The Last Lantern", "The Beast Throne", "The Sovereign"]

var _saved: PlayerProfile = PlayerProfile.new()
var _has_campaign: bool
var _setup: MarginContainer
var _list: VBoxContainer
var _trial: bool
var _battle: BattleController
var _realms: Array[RealmDef] = WorldCatalog.build_realms()


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = StoryUi.menu_theme()
	_has_campaign = SaveService.load_game(_saved) and _saved.is_campaign()
	var background: ColorRect = ColorRect.new()
	background.color = Color("#151c22")
	add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_setup = MarginContainer.new()
	for side: String in ["left", "right", "top", "bottom"]:
		_setup.add_theme_constant_override("margin_" + side, 36)
	add_child(_setup)
	_setup.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var layout: VBoxContainer = VBoxContainer.new()
	layout.add_theme_constant_override("separation", 16)
	_setup.add_child(layout)
	var heading: Label = Label.new()
	heading.text = "Boss Duels"
	heading.add_theme_font_size_override("font_size", 44)
	layout.add_child(heading)
	var tabs: HBoxContainer = HBoxContainer.new()
	layout.add_child(tabs)
	_button(tabs, "Campaign Rematches", func() -> void: _show_roster(false))
	_button(tabs, "Trial · All Bosses", func() -> void: _show_roster(true))
	_button(tabs, "Back to Title", func() -> void: closed.emit())
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list)
	_show_roster(false)


func _show_roster(trial: bool) -> void:
	_trial = trial
	for child: Node in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	var info: Label = Label.new()
	info.text = "Every boss is available. Trial uses a realm-matched starter deck." if trial else "Defeat a boss in the campaign and save to unlock its rematch."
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
	screen.configure_arena(false)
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
