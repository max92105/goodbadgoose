extends Node

var GameManager : GameManager = null : set = set_gamemanager

func set_gamemanager(game_manager: GameManager) -> void:
	if GameManager == null:
		GameManager = game_manager
