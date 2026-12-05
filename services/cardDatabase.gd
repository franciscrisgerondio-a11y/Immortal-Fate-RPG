## Provides an empty card catalog and validates deck structure.
extends Node


func get_card(_card_id: String) -> Resource:
	return null


func is_deck_valid(card_ids: Array[String]) -> bool:
	if card_ids.size() != Config.DECK_SIZE_REALM1:
		return false

	var copies_by_id: Dictionary = {}
	for card_id: String in card_ids:
		if card_id.is_empty():
			return false
		var copies: int = int(copies_by_id.get(card_id, 0)) + 1
		if copies > Config.MAX_COPIES:
			return false
		copies_by_id[card_id] = copies
	return true
