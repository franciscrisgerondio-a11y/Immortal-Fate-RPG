## Defines the single-slot save service interface for the foundation.
extends Node


func has_save() -> bool:
	return false


func save_game(_profile: Variant) -> bool:
	return false


func load_game(_profile: Variant) -> bool:
	return false
