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
			
			var fireblast = Skill.new()
			fireblast.name = "Fireblast"
			fireblast.description = "A single-target fire attack."
			fireblast.target_type = TargetingSystem.TargetTypes.Enemy
			fireblast.cost = 10
			fireblast.power = 50

			var fireball = Skill.new()
			fireball.name = "Fireball"
			fireball.description = "A fire spell that hits all enemies."
			fireball.target_type = TargetingSystem.TargetTypes.AllEnemies
			fireball.cost = 20
			fireball.power = 30

			var heal = Skill.new()
			heal.name = "Heal"
			heal.description = "Restore HP to one ally."
			heal.target_type = TargetingSystem.TargetTypes.Ally
			heal.cost = 8
			heal.power = -40  # Negative power = healing

			var mass_heal = Skill.new()
			mass_heal.name = "Mass Heal"
			mass_heal.description = "Restore HP to all allies."
			mass_heal.target_type = TargetingSystem.TargetTypes.AllAllies
			mass_heal.cost = 15
			mass_heal.power = -25
				
			var character1 = Character.new()
			character1.name = "Lazarus"
			character1.initiative = randi_range(5, 20)
			character1.skills.append(fireblast)
			character1.skills.append(fireball)
			character1.skills.append(heal)
			character1.skills.append(mass_heal)

			var character2 = Character.new()
			character2.name = "Thera"
			character2.initiative = randi_range(5, 20)
			
			var character3 = Character.new()
			character3.name = "Sarxian"
			character3.initiative = randi_range(5, 20)
			
			var character4 = Character.new()
			character4.name = "Jazog"
			character4.initiative = randi_range(5, 20)

			var players = [character1, character2, character3, character4]

			BattleManager.start_battle({
				background = region.background_path,
				enemies = encounter.enemies,
				players = players
			})
