class_name EncounterManager extends Node

var step_count := 0
var step_threshold := 9999
var is_step_counter_enabled := false

func _ready() -> void:
	Globals.event_bus.game_state_changed.connect(_on_game_state_changed)

func _on_game_state_changed(old_state, current_state) -> void:
	if current_state == GameState.States.EXPLORATION:
		match old_state:
			GameState.States.VICTORY, GameState.States.DEFEAT, GameState.States.MAP_CHANGED:
				_reset_counter()

func bind_player_signals(player: Player) -> void:
	if player:
		player.stepped_to_tile.connect(_on_player_step)

func enable_step_counter():
	is_step_counter_enabled = true

func disable_step_counter():
	is_step_counter_enabled = false

func _reset_counter():
	var region = Globals.exploration_manager.current_region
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
	if not Globals.game_manager._game_state.can_trigger_encounter():
		print("[EncounterManager] Skipping encounter: game is busy")
		return
	
	var region = Globals.exploration_manager.current_region
	if not region or not region.encounter_enabled:
		print("[EncounterManager] Encounters disabled for this region")
		return
	
	var encounter = _get_random_encounter(region)
	if encounter.is_empty():
		print("[EncounterManager] No valid encounters available")
		return
	
	print("[EncounterManager] Encounter triggered!")
	disable_step_counter()
	
	Globals.exploration_manager.player.disable_camera()
	
	var battle_data = _create_battle_data(encounter, region)
	Globals.battle_manager.initialize(battle_data)
	Globals.game_manager.change_gui_scene(SceneRegistry.BATTLE_SCREEN)

func _get_random_encounter(region: RegionResource) -> Array[Enemy]:
	if region.encounter_pool.is_empty():
		return []
	
	var encounter_resource: EncounterResource = region.encounter_pool.pick_random()
	return _create_encounter(encounter_resource)
	
func _create_encounter(encounter_resource: EncounterResource) -> Array[Enemy]:
	var enemies: Array[Enemy] = []

	for id in encounter_resource.enemy_counts.keys():
		var count = encounter_resource.enemy_counts[id]
		for i in count:
			var enemy = EnemyDatabase.create(id)
			if enemy:
				enemies.append(enemy)

	return enemies

func _create_battle_data(enemies: Array[Enemy], region: RegionResource) -> BattleConfig:
	var battle_config = BattleConfig.new()
	
	battle_config.characters = Globals.party_manager.active_party_order
	battle_config.enemies = enemies
	
	# Use region data
	battle_config.background_path = region.background_texture.resource_path if region.background_texture else ""
	battle_config.slot_layout_path = region.slot_layout_scene.resource_path if region.slot_layout_scene else ""
	battle_config.battle_music = region.battle_music
	
	return battle_config
