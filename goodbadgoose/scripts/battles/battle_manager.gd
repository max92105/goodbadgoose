extends Node

var battle_data := {}

func start_battle(encounter_data: Dictionary):
	if MapManager.current_map:
		MapManager.current_map.visible = false
	if MapManager.player:
		MapManager.player.visible = false
		
	GameManager.game_state.current_mode = GameState.Mode.BATTLE

	battle_data = encounter_data
	GameManager.change_ui_scene(SceneRegistry.BATTLE_SCREEN)

func end_battle():	
	if MapManager.current_map:
		MapManager.current_map.visible = true
	if MapManager.player:
		MapManager.player.visible = true
	
	GameManager.game_state.current_mode = GameState.Mode.EXPLORATION
	
	GameManager.enter_exploration()
