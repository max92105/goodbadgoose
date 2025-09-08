extends Node

var game_manager : GameManager = null : set = set_game_manager

func set_game_manager(value: GameManager) -> void:
	if game_manager == null:
		game_manager = value
