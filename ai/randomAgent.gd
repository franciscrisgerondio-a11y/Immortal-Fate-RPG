class_name RandomAgent
extends Agent

var _cards: Dictionary = {}


func _init(p_cards: Dictionary = {}) -> void:
	_cards = p_cards


func chooseTurn(state: BattleState, rng: RandomNumberGenerator) -> Array[Dictionary]:
	var actions: Array[Dictionary] = []
	var sim: BattleState = state.clone()
	var side: int = sim.active_side
	var guard: int = 0

	while not sim.battle_over and sim.active_side == side and guard < Config.AI_MAX_TURN_SAFETY:
		guard += 1
		var options: Array[Dictionary] = []
		var actor: Dictionary = sim.combatants[side]
		var hand: Array = actor["hand"]

		for idx: int in range(hand.size()):
			if BattleEngine.can_play_card(sim, side, idx, _cards):
				options.append({"type": "card", "index": idx})

		if BattleEngine.can_basic_strike(sim, side):
			options.append({"type": "basic_strike"})

		if options.is_empty():
			if int(actor["qi"]) <= 1 and rng.randf() < 0.5:
				actions.append({"type": "meditate"})
				BattleEngine.play_meditate(sim, side, rng)
			else:
				actions.append({"type": "end_turn"})
				BattleEngine.end_turn(sim, side)
			break

		var pick_idx: int = rng.randi_range(0, options.size() - 1)
		var chosen: Dictionary = options[pick_idx]
		actions.append(chosen)

		if str(chosen["type"]) == "card":
			BattleEngine.play_card(sim, side, int(chosen["index"]), _cards, rng)
		elif str(chosen["type"]) == "basic_strike":
			BattleEngine.play_basic_strike(sim, side)

	if not sim.battle_over and sim.active_side == side:
		actions.append({"type": "end_turn"})

	return actions
