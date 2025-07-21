extends Node

var step_count := 0
var step_threshold := 9999
var is_enabled := false

func bind_player_signals(player: Player) -> void:
	if player:
		player.stepped_to_tile.connect(_on_player_step)

func enable():
	is_enabled = true

func disable():
	is_enabled = false

func reset_counter():
	var region = MapManager.current_region
	step_threshold = randi() % (region.max_steps - region.min_steps + 1) + region.min_steps if region else -1
	step_count = 0
	print("[EncounterManager] New threshold:", step_threshold)

func _on_player_step(pos: Vector2):
	if not is_enabled:
		return
		
	step_count += 1
	if step_count >= step_threshold:
		trigger_encounter()

func trigger_encounter():
	if not GameManager.game_state.can_trigger_encounter():
		print("[EncounterManager] Skipping encounter: game is busy")
		return
	
	var region = MapManager.current_region
	if region:
		var encounter = region.get_random_encounter()
		if not encounter.is_empty():
			print("[EncounterManager] Encounter triggered!")
			disable()
			
			MapManager.player.disable_camera()
			
			BattleManager.start_battle({
				background = region.background_path,
				enemies = encounter.enemies})
