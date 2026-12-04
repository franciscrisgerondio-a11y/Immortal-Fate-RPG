class_name Agent
extends RefCounted


func chooseTurn(_state: BattleState, _rng: RandomNumberGenerator) -> Array[Dictionary]:
	var actions: Array[Dictionary] = [{"type": "end_turn"}]
	return actions
