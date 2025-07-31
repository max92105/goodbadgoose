extends Node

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
	var region = MapManager.current_region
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
	if not GameManager.game_state.can_trigger_encounter():
		print("[EncounterManager] Skipping encounter: game is busy")
		return
	
	var region = MapManager.current_region
	if region:
		var encounter = region.get_random_encounter()
		if not encounter.is_empty():
			print("[EncounterManager] Encounter triggered!")
			disable_step_counter()
			
			MapManager.player.disable_camera()
			
			BattleManager.start_battle(set_battle_data(encounter, region))

func set_battle_data(encounter : Array[Enemy], region : EncounterRegion) -> BattleData:
	var battle_data = BattleData.new()
	
	var fireblast = Skill.new()
	fireblast.name = "Fireblast"
	fireblast.target_type = TargetingSystem.TargetTypes.ENEMY
	fireblast.resource_cost = 1
	fireblast.effect_value = 20
	fireblast.effect_type = EffectTypes.Types.DAMAGE

	var fireball = Skill.new()
	fireball.name = "Fireball"
	fireball.target_type = TargetingSystem.TargetTypes.ALL_ENEMIES
	fireball.resource_cost = 2
	fireball.effect_value = 10
	fireball.effect_type = EffectTypes.Types.DAMAGE

	var heal = Skill.new()
	heal.name = "Heal"
	heal.target_type = TargetingSystem.TargetTypes.ALLY
	heal.resource_cost = 2
	heal.effect_value = 10
	heal.effect_type = EffectTypes.Types.HEAL

	var mass_heal = Skill.new()
	mass_heal.name = "Mass Heal"
	mass_heal.target_type = TargetingSystem.TargetTypes.ALL_ALLIES
	mass_heal.resource_cost = 2
	mass_heal.effect_value = 20
	mass_heal.effect_type = EffectTypes.Types.HEAL
		
	var character1 = Character.new()
	character1.name = "Lazarus"
	character1.max_hp = 20
	character1.current_hp = 20
	character1.initiative = randi_range(5, 20)
	character1.skills.append(fireblast)
	character1.skills.append(fireball)
	character1.skills.append(heal)
	character1.skills.append(mass_heal)

	var character2 = Character.new()
	character2.name = "Faolyhn"
	character2.max_hp = 20
	character2.current_hp = 20
	character2.initiative = randi_range(5, 20)
	
	var character3 = Character.new()
	character3.name = "Sarxian"
	character3.max_hp = 20
	character3.current_hp = 20
	character3.initiative = randi_range(5, 20)
	
	var character4 = Character.new()
	character4.name = "Jazog"
	character4.max_hp = 20
	character4.current_hp = 20
	character4.initiative = randi_range(5, 20)
	character4.skills.append(fireblast)
	character4.skills.append(fireball)
	character4.skills.append(heal)
	character4.skills.append(mass_heal)

	var characters = [character1, character2, character3, character4]
		
	battle_data.characters = characters;
	
	battle_data.background_path = region.background_path
	battle_data.slot_layout_path = region.slots_layout_path
	battle_data.enemies = encounter
	
	return battle_data
