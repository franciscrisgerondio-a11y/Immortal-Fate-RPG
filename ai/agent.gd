class_name Agent
extends RefCounted

var last_turn_decision_usec: int = 0


# Return the known part of the turn, through End Turn or the next revealed draw.
func chooseTurn(_state: BattleState, _rng: RandomNumberGenerator) -> Array[Dictionary]:
	var actions: Array[Dictionary] = [{"type": "end_turn"}]
	return actions


func play_turn(state: BattleState, cards: Dictionary, rng: RandomNumberGenerator) -> Array[BattleEvent]:
	var events: Array[BattleEvent] = []
	last_turn_decision_usec = 0
	var side: int = state.active_side
	for attempt: int in range(Config.MAX_CARDS_PER_TURN + 2):
		if state.battle_over or state.active_side != side:
			return events
		var replan: bool = false
		var started: int = Time.get_ticks_usec()
		var actions: Array[Dictionary] = chooseTurn(state, rng)
		last_turn_decision_usec += Time.get_ticks_usec() - started
		for action: Dictionary in actions:
			var resolved: Array[BattleEvent] = BattleEngine.apply_agent_action(state, side, action, cards, rng)
			events.append_array(resolved)
			if resolved.is_empty() or state.battle_over or state.active_side != side:
				break
			if drew_card(resolved):
				replan = true
				break
		if not replan:
			break
	events.append_array(BattleEngine.end_turn(state, side, rng))
	return events


static func drew_card(events: Array[BattleEvent]) -> bool:
	return events.any(func(event: BattleEvent) -> bool: return event.type == "card_drawn")


static func observation_seed(state: BattleState) -> int:
	var side: int = state.active_side
	var actor: Dictionary = state.combatants[side]
	var opponent: Dictionary = state.combatants[1 - side]
	return hash([
		state.opening_side, side, state.round_number, state.cards_played_this_turn,
		state.basic_strike_used_this_turn, actor["hand"], actor["hp"], actor["shield"], actor["qi"],
		opponent["hp"], opponent["shield"], opponent["qi"], opponent["hand"].size(),
	])
