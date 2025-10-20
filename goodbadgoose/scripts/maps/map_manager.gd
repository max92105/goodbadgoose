class_name MapManager extends Node

var current_map: Node = null
var player: Node = null

var current_region: EncounterRegion = null

func _ready():
	print("[MapManager] Ready")

func enter_new_map(target_map_scene_path: String, spawn_point_name: String):
	if not Globals.game_manager.game_state.can_trigger_map_transition():
		return
		
	Globals.game_manager.game_state.current_mode = GameState.Mode.TRANSITIONING
	
	_cleanup_current_map()
	
	Globals.game_manager.change_main_scene(target_map_scene_path)
	
	current_map = Globals.game_manager.current_main_scene
	
	_setup_region()
	_setup_player_at_spawn(spawn_point_name)

	await _reactivate_map_triggers()

	Globals.game_manager.game_state.current_mode = GameState.Mode.EXPLORATION

func resume_map_after_battle():
	player.enable_camera()
	_setup_player_return()

func _cleanup_current_map():
	if current_map:
		current_map.queue_free()
	current_map = null
	current_region = null

func _setup_region():
	current_region = current_map.get_node_or_null("EncounterRegion")

func _setup_player_at_spawn(spawn_point_name: String):
	var spawn = current_map.get_node_or_null(spawn_point_name) if spawn_point_name != "" else null
	player.global_position = spawn.global_position if spawn and spawn is Node2D else Vector2.ZERO

	_disable_map_triggers()
	reset_encounter_counter()

func _setup_player_return():
	reset_encounter_counter()

func _disable_map_triggers():
	print(current_map)
	for trigger in current_map.get_tree().get_nodes_in_group("map_transitions"):
		trigger.disable()

func _reactivate_map_triggers():
	await current_map.get_tree().create_timer(0.1).timeout

	for trigger in current_map.get_tree().get_nodes_in_group("map_transitions"):
		trigger.enable()

func prepare_player():
	if player == null:
		player = load(SceneRegistry.PLAYER_SCENE).instantiate()
		Globals.game_manager.add_child_to_main(player)
		Globals.encounter_manager.bind_player_signals(player)

func get_player_position() -> Vector2:
	return player.global_position if player != null else Vector2.ZERO
	
func reset_encounter_counter():
	if Globals.encounter_manager:
		Globals.encounter_manager.reset_counter()
		Globals.encounter_manager.enable_step_counter()
