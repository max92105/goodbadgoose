extends Node

var current_scene: Node = null

func _ready():
	print("[GameManager] Main scene loaded.")
	randomize()
	change_scene("res://scenes/TitleScreen.tscn")

func change_scene(path: String):
	if current_scene:
		remove_child(current_scene)
		current_scene.queue_free()

	var scene = load(path).instantiate()
	add_child(scene)  # Add to Main (not the root of the tree!)
	current_scene = scene
	print("[GameManager] Scene changed to:", path)
	
func change_scene_to_world(map_path: String, spawn_point: String = "Start"):
	if current_scene:
		remove_child(current_scene)
		current_scene.queue_free()

	current_scene = null  # We're now handing over to the MapManager
	MapManager.request_map_transition(map_path, spawn_point)
	
func get_main_root() -> Node:
	return get_tree().get_root().get_node("Main")
