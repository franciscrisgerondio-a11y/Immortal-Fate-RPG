class_name RandomAgent
extends Agent

var _cards: Dictionary = {}


func _init(p_cards: Dictionary = {}) -> void:
	_cards = p_cards


func chooseTurn(state: BattleState, _rng: RandomNumberGenerator) -> Array[Dictionary]:
	var actions: Array[Dictionary] = []
	var sim: BattleState = state.clone()
	var decisions: RandomNumberGenerator = RandomNumberGenerator.new()
	decisions.seed = observation_seed(state)
	var draws: RandomNumberGenerator = RandomNumberGenerator.new()
	draws.seed = decisions.seed
	var side: int = sim.active_side
	sim.combatants[side]["draw_pile"].sort()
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
			break

		var pick_idx: int = decisions.randi_range(0, options.size() - 1)
		var chosen: Dictionary = options[pick_idx]
		actions.append(chosen)

		if drew_card(BattleEngine.apply_agent_action(sim, side, chosen, _cards, draws)):
			return actions

	if not sim.battle_over and sim.active_side == side:
		actions.append({"type": "end_turn"})

	return actions
