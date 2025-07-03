extends CharacterBody2D

@export var speed := 400

var encounter_steps := 0
var step_threshold := 0
var last_tile := Vector2.ZERO

var encounter_enabled := false

func _ready():
	encounter_enabled = false
	call_deferred("reset_encounter_counter")
	print("[Player] Position:", global_position)

func _physics_process(delta):
	
	if not encounter_enabled:
		return
	
	var direction = Vector2.ZERO

	if Input.is_action_pressed("ui_right"):
		direction.x += 1
	if Input.is_action_pressed("ui_left"):
		direction.x -= 1
	if Input.is_action_pressed("ui_down"):
		direction.y += 1
	if Input.is_action_pressed("ui_up"):
		direction.y -= 1

	velocity = direction.normalized() * speed
	move_and_slide()
	
	var current_tile = global_position.floor()
	if current_tile != last_tile:
		encounter_steps += 1
		last_tile = current_tile

	if encounter_steps >= step_threshold:
		print("[Player] Encounter ready. Steps =", encounter_steps)
		try_trigger_encounter()

func reset_encounter_counter():
	var region = get_current_region()
	if region:
		step_threshold = rand_range_int(region.min_steps, region.max_steps)
		print("[Player] Step threshold set to:", step_threshold)
	else:
		step_threshold = 9999

	encounter_steps = 0
	last_tile = (global_position / 32).floor()
	encounter_enabled = true  # ✅ allow encounters now
	
func rand_range_int(min_val: int, max_val: int) -> int:
	return randi() % (max_val - min_val + 1) + min_val

func try_trigger_encounter():
	if not encounter_enabled:
		return  # ✅ battle system disabled
	var region = get_current_region()
	if region:
		var encounter = region.get_random_encounter()
		if not encounter.is_empty():
			print("[Player] Encounter triggered!")
			encounter_enabled = false  # ✅ block further encounters
			MapManager.store_return_context()
			BattleManager.start_battle({
				background = region.background_path,
				enemies = encounter.enemies
			}, MapManager.current_map_path, MapManager.player_spawn_name)
			
func get_current_region() -> EncounterRegion:
	return MapManager.current_region
