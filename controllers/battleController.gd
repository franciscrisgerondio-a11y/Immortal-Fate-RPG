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
var _enemy_agent: RandomAgent = null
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
	_enemy_agent = RandomAgent.new(CardDatabase.get_all_cards())

	_screen.card_play_requested.connect(_on_card_play_requested)
	_screen.basic_strike_requested.connect(_on_basic_strike_requested)
	_screen.meditate_requested.connect(_on_meditate_requested)
	_screen.end_turn_requested.connect(_on_end_turn_requested)


func start_battle(enemy: EnemyGenome, flag_id: String, is_tribulation: bool) -> void:
	_enemy = enemy
	_flag_id = flag_id
	_is_tribulation = is_tribulation
	_busy = true
	_state = BattleEngine.create_initial_state(_profile, enemy, CardDatabase.get_all_cards(), _rng)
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
	var events: Array[BattleEvent] = BattleEngine.play_card(_state, 0, hand_index, CardDatabase.get_all_cards(), _rng)
	await _play_events(events)
	if _state.battle_over:
		await _finish_battle()
		return
	_busy = false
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
			events = BattleEngine.play_card(_state, 1, int(act["index"]), CardDatabase.get_all_cards(), _rng)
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


func _finish_battle() -> void:
	_busy = false
	var won: bool = _state.winner_side == 0
	var summary: String = ""
	_cultivation.advance_time_slot()

	if won:
		_profile.hp = maxi(1, int(_state.combatants[0]["hp"]))
		_profile.stones += _enemy.reward_stones
		_cultivation.grant_xp(_enemy.reward_xp)
		summary = "Victory! Gained %d XP and %d Spirit Stones." % [_enemy.reward_xp, _enemy.reward_stones]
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
