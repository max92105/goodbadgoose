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

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if game_state.current_mode == GameState.Mode.EXPLORATION:
			open_game_menu()

func open_game_menu() -> void:
	change_gui_scene(SceneRegistry.GAME_MENU)
	get_tree().paused = true
	game_state.current_mode = GameState.Mode.MENU

func close_game_menu() -> void:
	clear_gui_scene(true)
	get_tree().paused = false
	game_state.current_mode = GameState.Mode.EXPLORATION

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
	
func enter_exploration() -> void:
	clear_gui_scene()
	Globals.map_manager.resume_map_after_battle()

func add_child_to_main(node: Node) -> void:
	main.add_child(node)

func add_child_to_gui(node: Node) -> void:
	gui.add_child(node)
