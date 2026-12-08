class_name ArenaScreen
extends Control

signal closed()

var _setup: PanelContainer
var _first_agent: OptionButton
var _second_agent: OptionButton
var _first_deck: OptionButton
var _second_deck: OptionButton
var _seed: LineEdit
var _paired_match: CheckBox
var _feedback: Label
var _match_root: Control
var _match_settings: Dictionary
var _set_game: int = 0
var _score: Array[int] = [0, 0]
var _comparing: bool = false
var _custom_decks: Array[Dictionary] = [{}, {}]
var _deck_editor: AcceptDialog
var _deck_slots: Array[OptionButton] = []
var _deck_validation: Label
var _editing_side: int
var _editing_school: String


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = StoryUi.menu_theme()

	StoryUi.backdrop(self, "BB03-10")

	var center: CenterContainer = CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_setup = PanelContainer.new()
	_setup.custom_minimum_size.x = 1200
	center.add_child(_setup)
	StoryUi.framed(_setup, 28)

	var form: VBoxContainer = VBoxContainer.new()
	form.add_theme_constant_override("separation", 18)
	_setup.add_child(form)
	var heading := StoryUi.heading(form, "AI Arena", 58)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var sides := HBoxContainer.new()
	sides.add_theme_constant_override("separation", 18)
	form.add_child(sides)
	_build_side(sides, 0)
	_build_side(sides, 1)
	_build_deck_editor()

	var match_options := HBoxContainer.new()
	match_options.add_theme_constant_override("separation", 16)
	form.add_child(match_options)
	StoryUi.caption(match_options, "Battle seed").size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_seed = LineEdit.new()
	_seed.text = str(Config.DEFAULT_GAME_SEED)
	_seed.max_length = 20
	_seed.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	match_options.add_child(_seed)
	_paired_match = CheckBox.new()
	_paired_match.text = "Two-game set · alternate who starts"
	_paired_match.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	match_options.add_child(_paired_match)

	_feedback = Label.new()
	_feedback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	form.add_child(_feedback)

	var buttons: HBoxContainer = HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	form.add_child(buttons)
	buttons.add_theme_constant_override("separation", 16)
	StoryUi.style_gold_button(_button(buttons, "Start Match", _start_selected))
	_button(buttons, "Combat Tutorial", _start_tutorial)
	_button(buttons, "Compare AIs", _compare_agents)
	_button(buttons, "Back", func() -> void: closed.emit())


func _build_side(parent: HBoxContainer, side: int) -> void:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	StoryUi.framed(panel, 18, StoryUi.JADE.darkened(0.28) if side == 0 else Color("#b77963"))
	parent.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	panel.add_child(column)
	StoryUi.heading(column, "First Fighter" if side == 0 else "Second Fighter", 32)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	column.add_child(row)
	var portrait := StoryUi.artwork(row, null)
	portrait.custom_minimum_size = Vector2(140, 148)
	var fields := GridContainer.new()
	fields.columns = 2
	fields.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fields.add_theme_constant_override("h_separation", 12)
	fields.add_theme_constant_override("v_separation", 10)
	row.add_child(fields)
	var agents: Array[String] = ["Minimax", "Random"]
	if side == 0:
		agents.push_front("You")
	var agent := _options(fields, "Control", agents)
	var decks: Array[String] = []
	for school: String in SchoolCards.NAMES:
		decks.append(school.capitalize())
	var deck := _options(fields, "School", decks)
	deck.select(decks.find("Sword"))
	var update_portrait: Callable = func(index: int) -> void:
		var school: String = deck.get_item_text(index).to_lower()
		var asset: String = str(TianxuWorld.DOMINIONS[school][5]).to_lower().replace(" ", "_")
		portrait.texture = AssetRegistry.sprite_preview(asset)
	update_portrait.call(deck.selected)
	deck.item_selected.connect(update_portrait)
	var edit := Button.new()
	edit.text = "Edit First Deck" if side == 0 else "Edit Second Deck"
	edit.theme_type_variation = &"TianxuQuiet"
	edit.pressed.connect(_open_deck_editor.bind(side))
	column.add_child(edit)
	if side == 0:
		_first_agent = agent
		_first_deck = deck
	else:
		_second_agent = agent
		_second_deck = deck


func _options(parent: GridContainer, title: String, choices: Array[String]) -> OptionButton:
	var label: Label = Label.new()
	label.text = title
	parent.add_child(label)
	var options: OptionButton = OptionButton.new()
	options.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for choice: String in choices:
		options.add_item(choice)
	parent.add_child(options)
	return options


func _button(parent: HBoxContainer, title: String, action: Callable) -> Button:
	var button: Button = Button.new()
	button.text = title
	button.pressed.connect(action)
	parent.add_child(button)
	return button


func _build_deck_editor() -> void:
	_deck_editor = ConfirmationDialog.new()
	_deck_editor.theme = theme
	_deck_editor.get_ok_button().text = "Use Deck"
	_deck_editor.confirmed.connect(_save_edited_deck)
	add_child(_deck_editor)

	var layout: VBoxContainer = VBoxContainer.new()
	layout.custom_minimum_size.x = 740
	_deck_editor.add_child(layout)
	var slots: GridContainer = GridContainer.new()
	slots.columns = 2
	layout.add_child(slots)
	for index: int in range(Config.deck_size(0)):
		var selector: OptionButton = _options(slots, "Card %d" % (index + 1), [])
		selector.item_selected.connect(func(_index: int) -> void: _validate_edited_deck())
		_deck_slots.append(selector)

	_deck_validation = Label.new()
	_deck_validation.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(_deck_validation)
	var reset: Button = Button.new()
	reset.text = "Reset to Starter Deck"
	reset.pressed.connect(func() -> void: _populate_deck_editor(RealmPreview.make_deck(_editing_school, 0)))
	layout.add_child(reset)


func _open_deck_editor(side: int) -> void:
	if _comparing:
		return
	_editing_side = side
	var selector: OptionButton = _first_deck if side == 0 else _second_deck
	_editing_school = selector.get_item_text(selector.selected).to_lower()
	_deck_editor.title = "%s Deck · %s" % ["First" if side == 0 else "Second", _editing_school.capitalize()]
	_populate_deck_editor(_arena_deck(side, _editing_school))
	_deck_editor.popup_centered_ratio(0.65)


func _populate_deck_editor(deck: Array[String]) -> void:
	var available: Array[CardDef] = CardDatabase.get_usable_cards_for_realm(1)
	for index: int in range(_deck_slots.size()):
		var selector: OptionButton = _deck_slots[index]
		selector.clear()
		for card: CardDef in available:
			if card.school_id != _editing_school and card.school_id != "universal":
				continue
			selector.add_item("%s (%d Qi)" % [card.display_name, card.qi_cost])
			var option: int = selector.item_count - 1
			selector.set_item_metadata(option, card.id)
			selector.set_item_tooltip(option, card.effect_text)
			var icon: Texture2D = AssetRegistry.get_card_texture(card)
			if icon != null:
				selector.set_item_icon(option, icon)
			if card.id == deck[index]:
				selector.select(option)
	_validate_edited_deck()


func _edited_deck() -> Array[String]:
	var deck: Array[String] = []
	for slot: OptionButton in _deck_slots:
		deck.append(str(slot.get_selected_metadata()))
	return deck


func _validate_edited_deck() -> void:
	var result: Dictionary = DeckRules.validate(_edited_deck(), 0, CardDatabase.get_all_cards())
	var errors: Array[String] = result["errors"]
	_deck_editor.get_ok_button().disabled = not bool(result["ok"])
	_deck_validation.text = "Ready to test" if errors.is_empty() else "\n".join(errors)


func _save_edited_deck() -> void:
	var deck: Array[String] = _edited_deck()
	if not bool(DeckRules.validate(deck, 0, CardDatabase.get_all_cards())["ok"]):
		return
	_custom_decks[_editing_side][_editing_school] = deck
	_feedback.text = "%s deck updated for this Arena session." % ["First" if _editing_side == 0 else "Second"]


func _arena_deck(side: int, school: String) -> Array[String]:
	if _custom_decks[side].has(school):
		var saved: Array[String] = _custom_decks[side][school]
		return saved.duplicate()
	return RealmPreview.make_deck(school, 0)


func _start_selected() -> void:
	if _comparing:
		return
	var seed_text: String = _seed.text.strip_edges()
	if not seed_text.is_valid_int():
		_feedback.text = "Enter a whole number for the battle seed."
		return
	_match_settings = {
		"seed": seed_text.to_int(),
		"first": _first_agent.get_item_text(_first_agent.selected),
		"second": _second_agent.get_item_text(_second_agent.selected),
		"first_school": _first_deck.get_item_text(_first_deck.selected).to_lower(),
		"second_school": _second_deck.get_item_text(_second_deck.selected).to_lower(),
		"tutorial": false,
		"paired": _paired_match.button_pressed,
	}
	_match_settings["first_deck"] = _arena_deck(0, _match_settings["first_school"])
	_match_settings["second_deck"] = _arena_deck(1, _match_settings["second_school"])
	_restart_match()


func _start_tutorial() -> void:
	if _comparing:
		return
	_match_settings = {
		"seed": Config.DEFAULT_GAME_SEED,
		"first": "You",
		"second": "Random",
		"first_school": "sword",
		"second_school": "blade",
		"first_deck": RealmPreview.make_deck("sword", 0),
		"second_deck": RealmPreview.make_deck("blade", 0),
		"tutorial": true,
	}
	_restart_match()


func _compare_agents() -> void:
	if _comparing:
		return
	var seed_text: String = _seed.text.strip_edges()
	if not seed_text.is_valid_int():
		_feedback.text = "Enter a whole number for the battle seed."
		return
	_comparing = true
	var school: String = _first_deck.get_item_text(_first_deck.selected).to_lower()
	var cards: Dictionary = CardDatabase.get_all_cards()
	var comparison_deck: Array[String] = _arena_deck(0, school)
	var minimax: MinimaxAgent = MinimaxAgent.new(cards, [], Config.AI_SAMPLES, true)
	var random: RandomAgent = RandomAgent.new(cards)
	var wins: int = 0
	var completed: int = 0
	var totals: Array[int] = [0, 0]
	var decisions: Array[int] = [0, 0]
	for seed_offset: int in range(5):
		for opening_side: int in range(2):
			_feedback.text = "Comparing identical %s decks (%d/10 matches)." % [school.capitalize(), completed]
			await get_tree().process_frame
			var rng: RandomNumberGenerator = RandomNumberGenerator.new()
			rng.seed = seed_text.to_int() + seed_offset
			var profile: PlayerProfile = PlayerProfile.new()
			profile.create_default()
			profile.main_school = school
			profile.deck = comparison_deck.duplicate()
			var enemy: EnemyGenome = EnemyGenome.new()
			enemy.main_school = school
			enemy.deck = profile.deck.duplicate()
			var state: BattleState = BattleEngine.create_initial_state(profile, enemy, cards, rng, opening_side)
			for turn: int in range(Config.AI_MAX_TURN_SAFETY):
				var side: int = state.active_side
				BattleEngine.start_turn(state, side, rng)
				if state.battle_over:
					break
				var agent: Agent = minimax if side == 0 else random
				agent.play_turn(state, cards, rng)
				totals[side] += agent.last_turn_decision_usec
				decisions[side] += 1
				if state.battle_over:
					break
				await get_tree().process_frame
			if state.battle_over:
				completed += 1
				wins += int(state.winner_side == 0)
	_feedback.text = (
		"%s decks · Minimax won %d/%d completed matches (%.0f%%).\n"
		+ "Mean turn decision time · Minimax %.2f ms · Random %.2f ms"
	) % [
		school.capitalize(), wins, completed, 100.0 * wins / maxi(1, completed),
		float(totals[0]) / maxi(1, decisions[0]) / 1000.0,
		float(totals[1]) / maxi(1, decisions[1]) / 1000.0,
	]
	_comparing = false


func _restart_match() -> void:
	_set_game = 0
	_score = [0, 0]
	_start_match()


func _start_match() -> void:
	_discard_match()
	_feedback.text = ""
	_setup.hide()
	_match_root = Control.new()
	add_child(_match_root)
	_match_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var screen: BattleScreen = BattleScreen.new()
	_match_root.add_child(screen)
	screen.arena_back_requested.connect(_back_to_setup)
	if _match_settings.get("paired", false):
		screen.rematch_requested.connect(_advance_set)
	else:
		screen.rematch_requested.connect(_restart_match)

	var profile: PlayerProfile = PlayerProfile.new()
	profile.create_default()
	profile.main_school = _match_settings["first_school"]
	profile.schools = [profile.main_school]
	profile.deck = _match_settings["first_deck"].duplicate()

	var enemy: EnemyGenome = EnemyGenome.new()
	enemy.main_school = _match_settings["second_school"]
	enemy.schools = [enemy.main_school]
	enemy.deck = _match_settings["second_deck"].duplicate()

	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = _match_settings["seed"]
	var battle: BattleController = BattleController.new()
	_match_root.add_child(battle)
	var realms: Array[RealmDef] = []
	battle.setup(screen, profile, null, realms, rng)
	var first: String = _match_settings["first"]
	screen.configure_arena(first != "You")
	battle.configure_arena(first, _match_settings["second"], _match_settings["tutorial"])
	if _match_settings.get("paired", false):
		screen.set_arena_set_progress(_set_progress())
		battle.battle_completed.connect(func(won: bool, _summary: String, _tribulation: bool, _flag: String) -> void:
			_record_set_game(screen, 0 if won else 1)
		, CONNECT_ONE_SHOT)
	battle.start_battle(enemy, "", false, BattleBackdrops.ARENA, _set_game)


func _set_progress() -> String:
	var opener: String = "Left" if _set_game == 0 else "Right"
	return "Game %d of 2 · %s opens · Left %d–%d Right" % [_set_game + 1, opener, _score[0], _score[1]]


func _record_set_game(screen: BattleScreen, winner: int) -> void:
	_score[winner] += 1
	if _set_game == 0:
		screen.set_arena_set_progress(_set_progress(), "Next Game")
		var winner_name: String = "Left side" if winner == 0 else "Right side"
		screen.set_log("%s wins Game 1. Right side opens Game 2." % winner_name)
		return
	screen.set_arena_set_progress(_set_progress(), "Replay Set")
	var result: String = "Set drawn" if _score[0] == _score[1] else ("Left side wins the set" if _score[0] > _score[1] else "Right side wins the set")
	screen.set_log("%s · %d–%d" % [result, _score[0], _score[1]])


func _advance_set() -> void:
	if _score[0] + _score[1] != _set_game + 1:
		return
	if _set_game == 0:
		_set_game = 1
		_start_match()
	else:
		_restart_match()


func _back_to_setup() -> void:
	_discard_match()
	_setup.show()


func _discard_match() -> void:
	if _match_root != null:
		_match_root.hide()
		_match_root.queue_free()
		_match_root = null
