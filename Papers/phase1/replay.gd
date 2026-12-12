extends SceneTree

# Write fresh results under build/ and compare them with the checked-in reference.
const Profiles = preload("res://ai/profiles.gd")
const REFERENCE := "res://Papers/phase1/"
const OUTPUT := "res://build/phase1/"
const SCHOOLS := ["fire", "earth", "sword"]
const REALMS := [1, 5, 9]
const ROOT := 42000
const NODES := 900
const STATS := ["max_hp", "atk", "def", "max_qi", "qi_regen"]
var cards := preload("res://services/cardDatabase.gd").build_default_cards()
var decisions := 0


class Recorder:
	extends MinimaxAgent
	var trace: Array[Dictionary] = []
	var valid := true

	func chooseTurn(state: BattleState, rng: RandomNumberGenerator) -> Array[Dictionary]:
		var moves := super.chooseTurn(state, rng)
		# Decode indices on a clone. A new draw starts a separate decision.
		var copy := state.clone()
		var replay_rng := RandomNumberGenerator.new()
		replay_rng.state = rng.state
		var played: Array[String] = []
		var seat := state.active_side
		for move: Dictionary in moves:
			played.append(copy.combatants[seat].hand[move.index] if move.type == "card" else move.type)
			if BattleEngine.apply_agent_action(copy, seat, move, _cards, replay_rng).is_empty():
				valid = false
				push_error("Illegal action in Minimax plan")
				return []
		trace.append({"seat": seat, "round": state.round_number, "plays": played,
			"depth": metrics.depth, "nodes": states_simulated})
		return moves


func _init() -> void:
	quit(0 if _run() else 1)


func _run() -> bool:
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT)) != OK:
		return false
	var settings := _settings()
	if settings.is_empty() or not _save("settings.jsonl", settings):
		return false
	var games: Array[String] = []
	for realm: int in REALMS:
		for i: int in SCHOOLS.size():
			for j: int in range(i, SCHOOLS.size()):
				var deal := ROOT + 100 * realm + 10 * i + j
				var pair := [Profiles.baseline(SCHOOLS[i], realm - 1), Profiles.baseline(SCHOOLS[j], realm - 1)]
				for left: int in (1 if i == j else 2):
					for opener: int in 2:
						var game := _match(pair[left], pair[1 - left], deal, opener)
						if game.is_empty():
							push_error("Incomplete match at deal %d" % deal)
							return false
						games.append(JSON.stringify(game))
		print("Realm %d complete" % realm)
	print("%d games, %d Minimax decisions" % [games.size(), decisions])
	return games.size() == 54 and decisions > 0 and _save("matches.jsonl", games)


func _settings() -> Array[String]:
	var rows: Array[String] = []
	var defaults := MinimaxAgent.new(cards)
	rows.append(JSON.stringify({"group": "B", "root": ROOT, "fixed_nodes": NODES, "samples": 1,
		"opening_shield": Config.SECOND_PLAYER_OPENING_SHIELD, "hand_size": Config.HAND_SIZE,
		"screen": {"nodes": 260, "samples": 1, "width": 6, "weights": defaults._weights,
			"combo": defaults.combo_priority}, "installed_profiles": []}))
	for school: String in SchoolCards.NAMES:
		for realm: int in Config.REALM_COUNT:
			for boss: bool in [false, true]:
				if ResourceLoader.exists(Profiles.path_for(school, realm, boss)):
					push_error("Phase 1 requires a checkout without deployed profiles.")
					return []
			var fighter := Profiles.baseline(school, realm)
			if not Profiles.valid(fighter, cards):
				push_error("Invalid reference profile for " + school)
				return []
			var player := _player(fighter)
			rows.append(JSON.stringify({"school": school, "realm": realm + 1, "stage": fighter.stage,
				"deck": fighter.deck, "weights": fighter.tactics, "combo": fighter.combo_priority,
				"width": fighter.beam_width, "shares": [fighter.share_a, fighter.share_b, fighter.share_c, fighter.share_d],
				"max_hp": player.get_max_hp(), "atk": player.get_atk(), "def": player.get_def(),
				"max_qi": player.get_max_qi(), "qi_regen": player.get_qi_regen()}))
	for id: String in cards:
		var card: CardDef = cards[id]
		var fields := {}
		for property: Dictionary in card.get_property_list():
			if property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and property.usage & PROPERTY_USAGE_STORAGE:
				fields[property.name] = card.get(property.name)
		rows.append(JSON.stringify(fields))
	return rows


func _player(fighter: EnemyGenome) -> PlayerProfile:
	var player := PlayerProfile.new()
	player.realm = fighter.realm
	player.stage = fighter.stage
	player.main_school = fighter.main_school
	player.deck = fighter.deck
	player.hp = player.get_max_hp()
	return player


func _match(left: EnemyGenome, right: EnemyGenome, deal: int, opener: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = deal
	var state := BattleEngine.create_initial_state(_player(left), right, cards, rng, opener)
	for key: String in STATS:
		if state.combatants[0][key] != state.combatants[1][key]:
			push_error("Unequal " + key)
			return {}
	var trace: Array[Dictionary] = []
	var agents: Array[Recorder] = []
	for fighter: EnemyGenome in [left, right]:
		var agent := Recorder.new(cards, fighter.tactics, 1, true)
		agent.configure(fighter)
		agent.node_limit = NODES
		agent.trace = trace
		agents.append(agent)
	for turn: int in Config.AI_MAX_TURN_SAFETY:
		var side := state.active_side
		BattleEngine.start_turn(state, side, rng)
		if not state.battle_over:
			agents[side].play_turn(state, cards, rng)
			if not agents[side].valid:
				return {}
		if state.battle_over:
			decisions += trace.size()
			return {"realm": left.realm + 1, "seats": [left.main_school, right.main_school],
				"deal": deal, "opener": opener, "winner": state.winner_side, "rounds": state.round_number,
				"final_hp": [state.combatants[0].hp, state.combatants[1].hp], "decisions": trace}
	return {}


func _save(filename: String, lines: Array[String]) -> bool:
	var file := FileAccess.open(OUTPUT + filename, FileAccess.WRITE)
	if file == null:
		return false
	for line: String in lines:
		file.store_line(line)
	file.close()
	var digest := FileAccess.get_sha256(OUTPUT + filename)
	print(filename, " SHA-256 ", digest)
	if digest.is_empty() or digest != FileAccess.get_sha256(REFERENCE + filename):
		push_error("Reference mismatch for " + filename)
		return false
	return true
