extends Node

var _game_manager : GameManager = null : set = set_gamemanager, get = get_gamemanager

func set_gamemanager(game_manager: GameManager) -> void:
	if _game_manager == null:
		_game_manager = game_manager

func get_gamemanager() -> GameManager:
	return _game_manager
