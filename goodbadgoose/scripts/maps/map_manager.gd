extends Node

var current_map: Node = null
var player: Node = null

var current_map_path := ""
var player_spawn_name := ""

var current_region: EncounterRegion = null  # 👈 NEW: reference to active region

@export var player_scene: PackedScene = preload("res://scenes/Player.tscn")

func _ready():
	print("[MapManager] Ready")

func request_map_transition(map_path: String, spawn_point_name: String = "Start"):
	current_map_path = map_path
	player_spawn_name = spawn_point_name
	
	print("[MapManager] Loading:", map_path, "→", spawn_point_name)

	# Clean up previous map
	if current_map:
		current_map.queue_free()
	current_region = null  # reset region reference

	# Load new map
	current_map = load(map_path).instantiate()
	GameManager.get_main_root().add_child(current_map)

	# Create player once
	if not player:
		player = player_scene.instantiate()
		GameManager.get_main_root().add_child(player)
		
	# Get region if present in the new map
	current_region = current_map.get_node_or_null("EncounterRegion")

	# Temporarily disable all map transition triggers
	for trigger in current_map.get_tree().get_nodes_in_group("map_transitions"):
		trigger.disable()

	# Move player to spawn point
	if spawn_point_name != "":
		var spawn = current_map.get_node_or_null(spawn_point_name)
		if spawn:
			player.global_position = spawn.global_position
		else:
			player.global_position = Vector2.ZERO
	else:
		player.global_position = BattleManager.player_return_position

	# ✅ Reset the encounter counter AFTER positioning the player
	if player.has_method("reset_encounter_counter"):
		player.call_deferred("reset_encounter_counter")

	# Re-enable transitions after short delay
	await get_tree().create_timer(0.1).timeout

	for trigger in current_map.get_tree().get_nodes_in_group("map_transitions"):
		trigger.enable()

func store_return_context():
	# This method is used before battle to remember where we came from
	current_map_path = current_map_path
	player_spawn_name = player_spawn_name
	
func get_player_position() -> Vector2:
	if player:
		return player.global_position
	return Vector2.ZERO
