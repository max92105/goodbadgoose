extends Node

var battle_data := {}
var in_battle := false

func start_battle(encounter_data: Dictionary):
	if MapManager.current_map:
		MapManager.current_map.visible = false
	if MapManager.player:
		MapManager.player.visible = false
		
	in_battle = true

	battle_data = encounter_data
	GameManager.change_ui_scene(SceneRegistry.BATTLE_SCREEN)

func end_battle():	
	if MapManager.current_map:
		MapManager.current_map.visible = true
	if MapManager.player:
		MapManager.player.visible = true
	
	in_battle = false
	
	GameManager.enter_exploration()
