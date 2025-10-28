class_name GameManager
extends Node

@export var main: Node2D
@export var gui: Control

var current_main_scene: Node
var current_gui_scene: Node

@onready var game_state := GameState.new()

func _init() -> void:
	Globals.set_game_manager(self)

func _ready() -> void:
	add_child(game_state)
	Globals.init_manager()
	change_gui_scene(SceneRegistry.TITLE_SCREEN)

func start_game() -> void:
	Globals.map_manager.prepare_player()
	clear_gui_scene(true)
	Globals.map_manager.enter_new_map(SceneRegistry.MAP1, "Start")

func change_main_scene(new_scene: String, delete: bool = true, keep_running: bool = false) -> void:
	if current_main_scene != null:
		if delete:
			current_main_scene.queue_free()
		elif keep_running:
			current_main_scene.visible = false
		else:
			gui.remove_child(current_main_scene)
	
	var scene: Node = load(new_scene).instantiate()
	main.add_child(scene)
	current_main_scene = scene

func change_gui_scene(new_scene: String, delete: bool = true, keep_running: bool = false) -> void:
	clear_gui_scene(delete, keep_running)
	
	var scene: Node = load(new_scene).instantiate()
	gui.add_child(scene)
	current_gui_scene = scene

func clear_gui_scene(delete: bool = true, keep_running: bool = false) -> void:
	if current_gui_scene != null:
		if delete:
			current_gui_scene.queue_free()
		elif keep_running:
			current_gui_scene.visible = false
		else:
			gui.remove_child(current_gui_scene)
	

#func change_ui_scene(scene_resource: PackedScene):
	#unload_current_scene()

	#var scene = scene_resource.instantiate()
	#add_child(scene)  
	#current_ui_scene = scene
	
#func load_map(target_map_scene_path: String, spawn_point: String):
	#unload_current_scene()
	#MapManager.prepare_player()
	#MapManager.enter_new_map(target_map_scene_path, spawn_point)
	
func enter_exploration() -> void:
	clear_gui_scene()
	Globals.map_manager.resume_map_after_battle()

func add_child_to_main(node: Node) -> void:
	main.add_child(node)

func add_child_to_gui(node: Node) -> void:
	gui.add_child(node)
