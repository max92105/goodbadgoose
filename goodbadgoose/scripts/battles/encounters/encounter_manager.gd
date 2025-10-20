class_name EncounterManager extends Node

var step_count := 0
var step_threshold := 9999
var is_step_counter_enabled := false

func bind_player_signals(player: Player) -> void:
	if player:
		player.stepped_to_tile.connect(_on_player_step)

func enable_step_counter():
	is_step_counter_enabled = true

func disable_step_counter():
	is_step_counter_enabled = false

func reset_counter():
	var region = Globals.map_manager.current_region
	step_threshold = randi() % (region.max_steps - region.min_steps + 1) + region.min_steps if region else -1
	step_count = 0
	print("[EncounterManager] New threshold:", step_threshold)

func _on_player_step(pos: Vector2):
	if not is_step_counter_enabled:
		return
		
	step_count += 1
	if step_count >= step_threshold:
		trigger_encounter()

func trigger_encounter():
	if not Globals.game_manager.game_state.can_trigger_encounter():
		print("[EncounterManager] Skipping encounter: game is busy")
		return
	
	var region =  Globals.map_manager.current_region
	if region:
		var encounter = region.get_random_encounter()
		if not encounter.is_empty():
			print("[EncounterManager] Encounter triggered!")
			disable_step_counter()
			
			Globals.map_manager.player.disable_camera()
			
			Globals.battle_manager.initialize(set_battle_data(encounter, region))
			Globals.game_manager.change_gui_scene(SceneRegistry.BATTLE_SCREEN)

func set_battle_data(encounter : Array[Enemy], region : EncounterRegion) -> BattleData:
	var battle_data = BattleData.new()
		
	battle_data.characters = Globals.party_manager.active_party_order;
	
	battle_data.background_path = region.background_path
	battle_data.slot_layout_path = region.slots_layout_path
	battle_data.enemies = encounter
	
	return battle_data
