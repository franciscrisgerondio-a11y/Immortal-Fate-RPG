class_name BattleController
extends Node

const Profiles = preload("res://ai/profiles.gd")

signal battle_completed(won: bool, summary: String, is_tribulation: bool, flag_id: String)
signal campaign_completed(won: bool, state: BattleState, events: Array[BattleEvent])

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
var _arena: bool = false
var _fixed_boss_duel: bool = false
var _first_agent: Agent
var _first_name: String
var _second_name: String
var _tutorial_step: int = -1
var _paused: bool = false
var _campaign_events: Array[BattleEvent] = []
var campaign_assist_used: bool = false
var _campaign_assist: Array[String] = []
var _campaign_assist_round: int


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

	_screen.card_play_requested.connect(_on_card_play_requested)
	_screen.basic_strike_requested.connect(_on_basic_strike_requested)
	_screen.end_turn_requested.connect(_on_end_turn_requested)
	_screen.mulligan_requested.connect(_on_mulligan_requested)
	_screen.assist_requested.connect(_on_pillar_assist)


func configure_arena(first: String, second: String, tutorial: bool, fixed_boss_duel: bool = false) -> void:
	_arena = true
	_fixed_boss_duel = fixed_boss_duel
	_first_name = first
	_second_name = second
	_tutorial_step = 0 if tutorial else -1
	_screen.arena_pause_changed.connect(func(paused: bool) -> void: _paused = paused)


func start_battle(
	enemy: EnemyGenome, flag_id: String, is_tribulation: bool, backdrop: String = BattleBackdrops.ARENA,
	opening_side: int = 0
) -> void:
	_enemy = enemy
	_enemy.display_name = TianxuCast.rename_legacy(_enemy.display_name)
	_flag_id = flag_id
	_is_tribulation = is_tribulation
	_busy = true
	_battle_cards = _base_cards.duplicate()
	# Authored boss stats, decks and encounter identity always take precedence.
	var strategy := enemy
	if enemy.is_boss:
		var champion := Profiles.champion(enemy.main_school, enemy.realm, true, _base_cards)
		if champion != null:
			strategy = champion
	_enemy_agent = MinimaxAgent.new(_base_cards, strategy.tactics, Config.AI_BOSS_SAMPLES if enemy.is_boss else Config.AI_SAMPLES)
	(_enemy_agent as MinimaxAgent).configure(strategy)
	if _arena and not _fixed_boss_duel:
		_enemy_agent = _make_arena_agent(_second_name)
		if _first_name != "You":
			_first_agent = _make_arena_agent(_first_name)
	_screen.reset_history()
	_campaign_events.clear()
	var deck_result: Dictionary = DeckRules.validate(_profile.deck, _profile.realm, _base_cards)
	if not bool(deck_result["ok"]):
		var errors: Array[String] = deck_result["errors"]
		push_warning("Deck validation: " + "; ".join(errors))
	_state = BattleEngine.create_initial_state(_profile, enemy, _battle_cards, _rng, opening_side)
	_state.combatants[1]["show_intent"] = _enemy_agent is MinimaxAgent
	if _profile.is_campaign():
		_state.combatants[0]["name"] = _profile.given_name
	if _arena and not _fixed_boss_duel:
		_state.combatants[0]["name"] = "%s (%s)" % [_first_name, _profile.main_school.capitalize()]
		_state.combatants[1]["name"] = "%s (%s)" % [_second_name, enemy.main_school.capitalize()]
	if _tutorial_step == 0:
		var draw_pile: Array = _state.combatants[0]["draw_pile"]
		for id: String in ["sword_a3", "universal_qi_shield"]:
			draw_pile.erase(id)
			draw_pile.append(id)
	_update_tutorial()
	_screen.set_background(backdrop)
	var player_art: String = AssetRegistry.hero_sprite(_profile.appearance)
	var enemy_art: String = enemy.asset_id
	if enemy_art.is_empty():
		enemy_art = TianxuCast.mentor_asset(enemy.main_school)
	_screen.battle_stage.configure(player_art, enemy_art)
	_screen.set_fighter_portraits(player_art, enemy_art)
	_screen.style_enemy_hp(enemy.is_boss)
	_screen.visible = true
	if _first_agent == null and opening_side == 1:
		await _run_enemy_turn()
		return
	var start_events: Array[BattleEvent] = BattleEngine.start_turn(_state, opening_side, _rng)
	await _play_events(start_events)
	if _first_agent != null:
		await _watch_match()
		return
	_busy = false
	_screen.render_state(_state, true)


func _make_arena_agent(agent_name: String) -> Agent:
	if agent_name == "Random":
		return RandomAgent.new(_base_cards)
	return MinimaxAgent.new(_base_cards, [], Config.AI_SAMPLES, true)


func _update_tutorial() -> void:
	match _tutorial_step:
		0:
			_screen.set_tutorial("Play Qi Shield. It costs 1 Qi and absorbs incoming damage.", "universal_qi_shield")
		1:
			_screen.set_tutorial("Play Twin Gleam. It costs 2 Qi and hits twice.", "sword_a3")
		2:
			_screen.set_tutorial("Twin Gleam's cooldown blocks another copy this turn. Choose End Turn to recover Qi and draw a card.", "", true)
		3:
			_screen.set_tutorial("Watch the enemy turn, then check how your Qi, cooldowns, and Shield change.")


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
	if not events.is_empty() and _tutorial_step in [0, 1]:
		_tutorial_step += 1
		_update_tutorial()
	await _play_events(events)
	if _state.battle_over:
		await _finish_battle()
		return
	_busy = false
	_screen.render_state(_state, true)


func configure_campaign_assist(cards: Array[String], ready_round: int) -> void:
	_campaign_assist = cards.duplicate()
	_campaign_assist_round = ready_round
	campaign_assist_used = false
	_screen.configure_assist(cards, ready_round)


func _on_pillar_assist(id: String) -> void:
	if _busy or _state == null or _state.battle_over or _state.active_side != 0:
		return
	if campaign_assist_used or id not in _campaign_assist or _state.round_number < _campaign_assist_round:
		return
	campaign_assist_used = true
	_campaign_assist.clear()
	_screen.configure_assist(_campaign_assist, _campaign_assist_round)
	_busy = true
	var hand: Array = _state.combatants[0]["hand"]
	hand.append(id)
	await _play_events(BattleEngine.play_card(_state, 0, hand.size() - 1, _battle_cards, _rng, true))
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


func _on_end_turn_requested() -> void:
	if _busy or _state == null or _state.battle_over:
		return
	if _tutorial_step == 2:
		_tutorial_step = 3
		_update_tutorial()
	_busy = true
	_screen.render_state(_state, false)
	var events: Array[BattleEvent] = BattleEngine.end_turn(_state, 0, _rng)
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

	await _run_agent_actions(1, _enemy_agent)
	if _state.battle_over:
		await _finish_battle()
		return

	var p_start: Array[BattleEvent] = BattleEngine.start_turn(_state, 0, _rng)
	await _play_events(p_start)
	if _state.battle_over:
		await _finish_battle()
		return

	_busy = false
	if _tutorial_step == 3:
		_tutorial_step = 4
		_state.battle_over = true
		_screen.set_tutorial("Tutorial complete. You spent Qi, raised a Shield, used a card on cooldown, and ended a turn.")
		_screen.set_log("Review Battle History or go back to the Arena to play a full match.")
		_screen.render_state(_state, false)
		return
	_screen.render_state(_state, true)


func _watch_match() -> void:
	while not _state.battle_over:
		while _paused:
			await get_tree().process_frame
		var side: int = _state.active_side
		await _run_agent_actions(side, _first_agent if side == 0 else _enemy_agent)
		if not _state.battle_over:
			await _play_events(BattleEngine.start_turn(_state, _state.active_side, _rng))
	await _finish_battle()


func _run_agent_actions(side: int, agent: Agent) -> void:
	var minimax: MinimaxAgent = agent as MinimaxAgent
	if minimax != null:
		minimax.capture_breakdown = true
	for attempt: int in range(Config.MAX_CARDS_PER_TURN + 2):
		if _state.battle_over or _state.active_side != side:
			break
		var start_usec: int = Time.get_ticks_usec()
		var actions: Array[Dictionary] = agent.chooseTurn(_state, _rng)
		var duration_ms: float = (Time.get_ticks_usec() - start_usec) / 1000.0
		var actor: String = _state.combatants[side]["name"]
		if minimax != null:
			_screen.record_ai_decision(_state.round_number, actor, duration_ms,
				minimax.plans_evaluated, minimax.states_simulated, minimax.decision_breakdown)
		else:
			_screen.record_ai_decision(_state.round_number, actor, duration_ms)
		var replan: bool = false
		for action: Dictionary in actions:
			var events: Array[BattleEvent] = BattleEngine.apply_agent_action(_state, side, action, _base_cards, _rng)
			await _play_events(events)
			if events.is_empty() or _state.battle_over or _state.active_side != side:
				break
			if Agent.drew_card(events):
				replan = true
				break
		if not replan:
			break
	if not _state.battle_over and _state.active_side == side:
		await _play_events(BattleEngine.end_turn(_state, side, _rng))


func _play_events(events: Array[BattleEvent]) -> void:
	if events.is_empty():
		return
	var first: BattleEvent = events[0]
	var card: CardDef = _battle_cards.get(first.card_id) if first.type == "card_played" else null
	if card != null:
		_screen.set_skill_animating(true)
	if _profile.is_campaign():
		_campaign_events.append_array(events)
		_snapshot_campaign_combat()
	var playback: float = 0.35 if _first_agent != null else 1.0
	var next_event: int = 0
	if card != null:
		next_event = await _play_card_sequence(events, card, playback)
		_screen.set_skill_animating(false)
	for index: int in range(next_event, events.size()):
		var ev: BattleEvent = events[index]
		_show_event(ev)
		_screen.render_state(_state, false)
		var sec: float = maxf(0.05, float(ev.animation_ms) / 1000.0) * playback
		if ev.type != "battle_ended" or int(_state.combatants[ev.target_side]["hp"]) <= 0:
			_screen.battle_stage.play_event(ev, sec)
		var timer: SceneTreeTimer = get_tree().create_timer(sec)
		await timer.timeout


func _play_card_sequence(events: Array[BattleEvent], card: CardDef, playback: float) -> int:
	var played: BattleEvent = events[0]
	var next_event: int = 1
	var hits: int = 0
	var hp_damage: int = 0
	var blocked: bool = true
	# The engine reports a card's direct damage before its other results.
	while next_event < events.size() and events[next_event].type == "damage":
		var damage: BattleEvent = events[next_event]
		hits += int(damage.details.get("hits", 1))
		hp_damage += damage.hp_damage()
		blocked = blocked and int(damage.details.get("blocked", 0)) >= damage.amount
		next_event += 1
	_show_event(played)
	await _screen.battle_stage.play_skill(card, played.actor_side, played.target_side, hits, blocked, playback,
		func() -> void:
			for index: int in range(1, next_event):
				_show_event(events[index])
			_screen.render_state(_state, false)
			_screen.battle_stage.show_damage(played.target_side, hp_damage)
	)
	return next_event


func _show_event(event: BattleEvent) -> void:
	_screen.record_event(_state.round_number, event)
	_screen.set_log(event.message)


func _snapshot_campaign_combat() -> void:
	var own: Dictionary = _state.combatants[0]
	var foe: Dictionary = _state.combatants[1]
	var event: BattleEvent = BattleEvent.new("campaign_snapshot")
	event.details = {
		"round": _state.round_number,
		"hp": own["hp"],
		"enemy_qi": foe["qi"],
		"enemy_shield": foe["shield"],
		"statuses": _observed_stacks(own),
		"enemy_statuses": _observed_stacks(foe),
	}
	_campaign_events.append(event)


func _observed_stacks(fighter: Dictionary) -> Dictionary:
	var counts: Dictionary = {}
	for key: String in fighter["statuses"]:
		counts[key] = SchoolCombat.stacks(fighter, key)
	return counts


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
	if _profile.is_campaign():
		_screen.hide()
		campaign_completed.emit(won, _state, _campaign_events.duplicate())
		return
	if _arena:
		_screen.finish_arena(_state)
		battle_completed.emit(won, "", false, "")
		return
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
