extends Node

var battle_data := {}
var return_map_path := ""
var return_spawn := ""

var player_return_position := Vector2.ZERO

func start_battle(encounter_data: Dictionary, return_map: String, spawn: String = "Start"):
	if MapManager.current_map:
		MapManager.current_map.visible = false
	if MapManager.player:
		MapManager.player.visible = false

	var player_position := MapManager.get_player_position()

	battle_data = encounter_data
	return_map_path = return_map
	return_spawn = ""  # no spawn — we’ll use the position
	player_return_position = player_position

	GameManager.change_scene("res://scenes/battles/BattleScene.tscn")

func end_battle():	
	if MapManager.current_map:
		MapManager.current_map.visible = true
	if MapManager.player:
		MapManager.player.visible = true
		
	GameManager.change_scene_to_world(return_map_path, return_spawn)
