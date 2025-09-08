extends Node
@onready var game_state := GameState.new()
@onready var game_menu := SceneRegistry.GAME_MENU.instantiate()

var current_ui_scene: Node = null

func _ready():
	randomize()

	add_child(game_state)
	add_child_to_main(game_menu)
	
	game_menu.visible = false	

	change_ui_scene(SceneRegistry.TITLE_SCREEN)

func change_ui_scene(scene_resource: PackedScene):
	unload_current_scene()

	var scene = scene_resource.instantiate()
	add_child(scene)  
	current_ui_scene = scene
	
func load_map(target_map_scene_path: String, spawn_point: String):
	unload_current_scene()
	MapManager.prepare_player()
	MapManager.enter_new_map(target_map_scene_path, spawn_point)
	
func enter_exploration():
	unload_current_scene()
	MapManager.resume_map_after_battle()

func unload_current_scene():
	if current_ui_scene:
		remove_child(current_ui_scene)
		current_ui_scene.queue_free()
		current_ui_scene = null
	
func add_child_to_main(node :Node):
	var root = get_tree().get_root().get_node("Main")
	root.add_child(node)
	
func _process(_delta):
	if Input.is_action_just_pressed("ui_cancel"):
		if game_state.current_mode == GameState.Mode.EXPLORATION:
			toggle_game_menu()
		elif game_state.current_mode == GameState.Mode.MENU:
			toggle_game_menu()

func toggle_game_menu():
	game_menu.visible = !game_menu.visible
	get_tree().paused = game_menu.visible
	game_state.current_mode = (
		GameState.Mode.MENU if game_menu.visible else GameState.Mode.EXPLORATION
	)
