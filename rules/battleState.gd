class_name BattleState
extends RefCounted

var round_number: int = 0
var turn_number: int = 1
var opening_side: int = 0
var active_side: int = 0
var cards_played_this_turn: int = 0
var basic_strike_used_this_turn: bool = false
var battle_over: bool = false
var winner_side: int = -1
var combatants: Array[Dictionary] = []
var card_costs: Dictionary = {}


func clone() -> BattleState:
	var copy: BattleState = BattleState.new()
	copy.round_number = round_number
	copy.turn_number = turn_number
	copy.opening_side = opening_side
	copy.active_side = active_side
	copy.cards_played_this_turn = cards_played_this_turn
	copy.basic_strike_used_this_turn = basic_strike_used_this_turn
	copy.battle_over = battle_over
	copy.winner_side = winner_side
	# Minimax freezes its private cost table once. Live clones stay independent.
	copy.card_costs = card_costs if card_costs.is_read_only() else card_costs.duplicate()
	var cloned_combatants: Array[Dictionary] = []
	for c: Dictionary in combatants:
		cloned_combatants.append(c.duplicate(true))
	copy.combatants = cloned_combatants
	return copy


func get_combatant(side: int) -> Dictionary:
	return combatants[side]
