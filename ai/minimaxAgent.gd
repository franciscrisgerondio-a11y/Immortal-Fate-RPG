class_name MinimaxAgent
extends Agent


func chooseTurn(state: BattleState, _rng: RandomNumberGenerator) -> Array[Dictionary]:
	var actions: Array[Dictionary] = []
	if BattleEngine.can_basic_strike(state, state.active_side):
		actions.append({"type": "basic_strike"})
	actions.append({"type": "end_turn"})
	return actions
