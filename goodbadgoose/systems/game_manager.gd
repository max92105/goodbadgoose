class_name GameManager
extends Node

@export var main: Node2D
@export var gui: Control

var current_main_scene: Node
var current_gui_scene: Node

@onready var _game_state := GameState.new()

func _init() -> void:
	Globals.set_game_manager(self)

func _ready() -> void:
	add_child(_game_state)
	Globals.init_managers()
	
	change_gui_scene(SceneRegistry.TITLE_SCREEN)
	
	Globals.event_bus.start_new_game_pressed.connect(_on_start_new_game_pressed)
	Globals.event_bus.game_state_changed.connect(_on_game_state_changed)
	Globals.event_bus.resume_game_pressed.connect(_on_resume_game_pressed)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_game_state.set_menu_state()

func _on_game_state_changed(old_state, current_state) -> void:
	if current_state == GameState.States.MENU:
		_open_game_menu()
	
	if old_state == GameState.States.MENU:
		_close_game_menu()

func _on_start_new_game_pressed() -> void:
	Globals.exploration_manager.prepare_player()
	Globals.exploration_manager.enter_new_map(SceneRegistry.MAP1, "Start")

func _on_resume_game_pressed() -> void:
	_game_state.set_exploration_state()

func _open_game_menu() -> void:
		change_gui_scene(SceneRegistry.GAME_MENU)
		get_tree().paused = true

func _close_game_menu() -> void:
	clear_gui_scene(true)
	get_tree().paused = false

func change_main_scene(new_scene: String) -> void:
	clear_gui_scene(true)
	Loader.loadScene(current_main_scene, new_scene)
	await Loader.SCENE_LOADED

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
	Globals.exploration_manager.resume_map_after_battle()

func add_child_to_main(node: Node) -> void:
	main.add_child(node)

func add_child_to_gui(node: Node) -> void:
	gui.add_child(node)
