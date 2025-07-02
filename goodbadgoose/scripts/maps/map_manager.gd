extends Node

var current_map: Node = null
var player: Node = null

@export var player_scene: PackedScene = preload("res://scenes/Player.tscn")

func _ready():
	print("[MapManager] Ready")

func request_map_transition(map_path: String, spawn_point_name: String = "Start"):
	print("[MapManager] Loading:", map_path, "→", spawn_point_name)

	# Clean up previous map
	if current_map:
		current_map.queue_free()

	# Load new map
	current_map = load(map_path).instantiate()
	GameManager.get_main_root().add_child(current_map)

	# Create player once
	if not player:
		player = player_scene.instantiate()
		GameManager.get_main_root().add_child(player)

	# Temporarily disable all map transition triggers
	for trigger in current_map.get_tree().get_nodes_in_group("map_transitions"):
		trigger.disable()

	# Move player to spawn point
	var spawn = current_map.get_node_or_null(spawn_point_name)
	if spawn:
		player.global_position = spawn.global_position
	else:
		player.global_position = Vector2.ZERO

	# Re-enable transitions after short delay
	await get_tree().create_timer(0.1).timeout

	for trigger in current_map.get_tree().get_nodes_in_group("map_transitions"):
		trigger.enable()
