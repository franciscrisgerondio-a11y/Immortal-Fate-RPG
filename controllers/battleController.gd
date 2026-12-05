class_name BattleController
extends Node

signal battle_completed(won: bool, summary: String, is_tribulation: bool, flag_id: String)

var _screen: BattleScreen = null
var _state: BattleState = null
var _enemy: EnemyGenome = null
var _profile: PlayerProfile = null
var _cultivation: CultivationController = null
var _realms: Array[RealmDef] = []
var _rng: RandomNumberGenerator = null
var _enemy_agent: Agent = null
var _battle_cards: Dictionary = {}
var _base_cards: Dictionary = {}
var _flag_id: String = ""
var _is_tribulation: bool = false
var _busy: bool = false


func setup(
	p_screen: BattleScreen,
	p_profile: PlayerProfile,
	p_cultivation: CultivationController,
	p_realms: Array[RealmDef],
	p_rng: RandomNumberGenerator
) -> void:
	_screen = p_screen
	_profile = p_profile
	_cultivation = p_cultivation
	_realms = p_realms
	_rng = p_rng
	_base_cards = CardDatabase.get_all_cards()
	_enemy_agent = RandomAgent.new(_base_cards)

	_screen.card_play_requested.connect(_on_card_play_requested)
	_screen.basic_strike_requested.connect(_on_basic_strike_requested)
	_screen.meditate_requested.connect(_on_meditate_requested)
	_screen.end_turn_requested.connect(_on_end_turn_requested)
	_screen.mulligan_requested.connect(_on_mulligan_requested)


func start_battle(enemy: EnemyGenome, flag_id: String, is_tribulation: bool) -> void:
	_enemy = enemy
	_flag_id = flag_id
	_is_tribulation = is_tribulation
	_busy = true
	_battle_cards = _base_cards.duplicate()
	_enemy_agent = MinimaxAgent.new(_base_cards, enemy.tactics, Config.AI_BOSS_SAMPLES if enemy.is_boss else Config.AI_SAMPLES)
	var deck_result: Dictionary = DeckRules.validate(_profile.deck, _profile.realm, _base_cards)
	if not bool(deck_result["ok"]):
		var errors: Array[String] = deck_result["errors"]
		push_warning("Deck validation: " + "; ".join(errors))
	_state = BattleEngine.create_initial_state(_profile, enemy, _battle_cards, _rng)
	_screen.visible = true
	var start_events: Array[BattleEvent] = BattleEngine.start_turn(_state, 0, _rng)
	await _play_events(start_events)
	_busy = false
	_screen.render_state(_state, true)


func _on_card_play_requested(hand_index: int) -> void:
	if _busy or _state == null or _state.battle_over:
		return
	_busy = true
	_screen.render_state(_state, false)
	var hand: Array = _state.combatants[0]["hand"]
	var id: String = str(hand[hand_index]) if hand_index >= 0 and hand_index < hand.size() else ""
	var base: CardDef = _base_cards.get(id)
	var level: int = int(_profile.upgrades.get(id, 0))
	if base != null and level > 0:
		var upgraded: CardDef = base.duplicate() as CardDef
		var scale: float = 1.0 + 0.10 * level
		upgraded.power *= scale
		upgraded.shield_power *= scale
		upgraded.heal_fraction *= scale
		_battle_cards[id] = upgraded
	var events: Array[BattleEvent] = BattleEngine.play_card(_state, 0, hand_index, _battle_cards, _rng)
	await _play_events(events)
	if _state.battle_over:
		await _finish_battle()
		return
	_busy = false
	_screen.render_state(_state, true)


func _on_mulligan_requested(indices: Array[int]) -> void:
	if _busy or _state == null:
		return
	BattleEngine.mulligan(_state, 0, indices, _rng)
	_screen.render_state(_state, true)


func _on_basic_strike_requested() -> void:
	if _busy or _state == null or _state.battle_over:
		return
	_busy = true
	_screen.render_state(_state, false)
	var events: Array[BattleEvent] = BattleEngine.play_basic_strike(_state, 0)
	await _play_events(events)
	if _state.battle_over:
		await _finish_battle()
		return
	_busy = false
	_screen.render_state(_state, true)


func _on_meditate_requested() -> void:
	if _busy or _state == null or _state.battle_over:
		return
	_busy = true
	_screen.render_state(_state, false)
	var events: Array[BattleEvent] = BattleEngine.play_meditate(_state, 0, _rng)
	await _play_events(events)
	if _state.battle_over:
		await _finish_battle()
		return
	await _run_enemy_turn()


func _on_end_turn_requested() -> void:
	if _busy or _state == null or _state.battle_over:
		return
	_busy = true
	_screen.render_state(_state, false)
	var events: Array[BattleEvent] = BattleEngine.end_turn(_state, 0)
	await _play_events(events)
	await _run_enemy_turn()


func _run_enemy_turn() -> void:
	if _state.battle_over:
		await _finish_battle()
		return

	var start_events: Array[BattleEvent] = BattleEngine.start_turn(_state, 1, _rng)
	await _play_events(start_events)
	if _state.battle_over:
		await _finish_battle()
		return

	var actions: Array[Dictionary] = _enemy_agent.chooseTurn(_state, _rng)
	for act: Dictionary in actions:
		if _state.battle_over or _state.active_side != 1:
			break
		var act_type: String = str(act["type"])
		var events: Array[BattleEvent] = []
		if act_type == "card":
			events = BattleEngine.play_card(_state, 1, int(act["index"]), _base_cards, _rng)
		elif act_type == "basic_strike":
			events = BattleEngine.play_basic_strike(_state, 1)
		elif act_type == "meditate":
			events = BattleEngine.play_meditate(_state, 1, _rng)
		else:
			events = BattleEngine.end_turn(_state, 1)
		await _play_events(events)
		if _state.battle_over:
			await _finish_battle()
			return

	if not _state.battle_over and _state.active_side == 1:
		var end_events: Array[BattleEvent] = BattleEngine.end_turn(_state, 1)
		await _play_events(end_events)

	var p_start: Array[BattleEvent] = BattleEngine.start_turn(_state, 0, _rng)
	await _play_events(p_start)
	if _state.battle_over:
		await _finish_battle()
		return

	_busy = false
	_screen.render_state(_state, true)


func _play_events(events: Array[BattleEvent]) -> void:
	for ev: BattleEvent in events:
		_screen.set_log(ev.message)
		_screen.render_state(_state, false)
		var sec: float = maxf(0.05, float(ev.animation_ms) / 1000.0)
		var timer: SceneTreeTimer = get_tree().create_timer(sec)
		await timer.timeout


func _roll_comprehension() -> String:
	if not _enemy.evolved:
		return ""
	var candidates: Array[CardDef] = []
	var seen: Dictionary = {}
	for id: String in _enemy.deck:
		if seen.has(id):
			continue
		seen[id] = true
		var card: CardDef = _base_cards.get(id)
		if card == null or card.required_realm > _profile.realm + 1 or int(_profile.collection.get(id, 0)) >= Config.MAX_OWNED_COPIES:
			continue
		if DeckRules.is_player_school(card.school_id) and _rng.randf() < Config.LOOT_CHANCE:
			candidates.append(card)
	if candidates.is_empty():
		return ""
	var chosen: CardDef = candidates[_rng.randi_range(0, candidates.size() - 1)]
	_profile.learn_copy(chosen.id)
	return chosen.display_name


func _finish_battle() -> void:
	_busy = false
	var won: bool = _state.winner_side == 0
	var summary: String = ""
	_cultivation.advance_time_slot()

	if won:
		_profile.hp = maxi(1, int(_state.combatants[0]["hp"]))
		var k: int = _profile.get_stage_index()
		var gap: float = clampf(1.0 - 0.25 * (_profile.realm - _enemy.realm), 0.0, 1.25)
		var xp: int = roundi(Config.battle_xp(k) * _enemy.xp_mult * gap)
		var stone_mult: float = float(Config.BOSS_STONE_MULT) if _enemy.is_boss else _enemy.xp_mult
		var stones: int = roundi(Config.battle_stones(k) * stone_mult)
		_profile.stones += stones
		_cultivation.grant_xp(xp)
		summary = "Victory! Gained %d XP and %d Spirit Stones." % [xp, stones]
		if not _is_tribulation and _profile.realm < Config.REALM_COUNT - 1:
			RealmPreview.grant_path_material(_profile)
			var gate: RealmDef = _realms[_profile.realm]
			if _profile.get_item_count(gate.gate_item_id) < RealmPreview.material_count(_profile.realm):
				_profile.add_item(gate.gate_item_id, 1)
				summary += " Found " + gate.gate_item_name + "."
		var learned: String = _roll_comprehension()
		if not learned.is_empty():
			summary += " Comprehended " + learned + "."
		if not _flag_id.is_empty():
			_profile.set_defeated(_flag_id, true)
		if _is_tribulation:
			summary = _cultivation.complete_realm_breakthrough(_realms)
	else:
		_profile.hp = _profile.get_max_hp()
		if _is_tribulation:
			_profile.tribulation_cooldown_until_day = _profile.total_days + Config.TRIBULATION_RETRY_DAYS
			summary = "Defeated in Tribulation! Returned to the inn. Retry after Day %d." % _profile.tribulation_cooldown_until_day
		else:
			summary = "Defeated! Awakened at the last inn with full HP."

	_screen.visible = false
	battle_completed.emit(won, summary, _is_tribulation, _flag_id)
