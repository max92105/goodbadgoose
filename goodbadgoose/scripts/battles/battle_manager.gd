extends Node

var battle_scene: Node = null

var turn_manager: TurnManager
var data: BattleData
var targeting_system: TargetingSystem

func register_battle_scene(scene: Node):
	battle_scene = scene

func start_battle(battle_data: BattleData):
	if MapManager.current_map:
		MapManager.current_map.visible = false
	if MapManager.player:
		MapManager.player.visible = false

	GameManager.game_state.current_mode = GameState.Mode.BATTLE

	data = battle_data
	turn_manager = TurnManager.create(data.characters + data.enemies)
	targeting_system = TargetingSystem.new()
	targeting_system.target_confirmed.connect(_on_targets_selected)
	
	await GameManager.change_ui_scene(SceneRegistry.BATTLE_SCREEN)
	
	next_turn()

func end_battle():
	
	GameManager.game_state.current_mode = GameState.Mode.EXPLORATION
		
	await display_victory_screen()
	
	if MapManager.current_map:
		MapManager.current_map.visible = true
	if MapManager.player:
		MapManager.player.visible = true
		
	GameManager.enter_exploration()
	
func display_victory_screen():
	var experience = 120
	var gold = 50
	var leveled_up: Array[String] = []
	var loot: Array[InventoryItem] = []

	# Example: fixed loot (in real case, generated per enemy or encounter)
	loot.append(InventoryItem.new().update({
		item = InventoryManager._create_item_by_id("potion"),
		quantity = 2
	}))
	loot.append(InventoryItem.new().update({
		item = InventoryManager._create_item_by_id("bomb"),
		quantity = 1
	}))

	for character in data.characters:
		if character is Character:
			var before = character.level
			character.gain_exp(experience)
			if character.level > before:
				leveled_up.append(character.name)

	for item in loot:
		InventoryManager.add(item.item, item.quantity)

	battle_scene.clear_character_panels()
		
	var victory_screen = SceneRegistry.VICTORY_SCREEN.instantiate()
	add_child(victory_screen)
	victory_screen.show_results(experience, gold, data.characters, loot)

	await victory_screen.continue_pressed
	victory_screen.queue_free()

func get_current_turn_actor():
	return turn_manager.current_turn.actor

func next_turn():
	turn_manager.advance_to_next_turn()
	var actor = get_current_turn_actor()
	
	print("[BattleManager] It's now ", actor.name, "’s turn")

	await battle_scene.update_character_panels(data.characters)

	if actor is Character:
		start_character_turn(actor)	
	else:
		start_enemy_turn(actor)

func start_character_turn(actor : BattleActor):
	battle_scene._show_command_menu(actor)
	
func start_enemy_turn(actor : BattleActor):
	var enemy_sprite = battle_scene._find_sprite_for_actor(actor)
	if enemy_sprite:
		BattleVFX.show_floating_text(enemy_sprite, "Preparing an attack !", Color.WHITE_SMOKE)

	await battle_scene.wait(1.0)

	var valid_targets = data.characters.filter(func(character): return not character.is_dead())

	var target = [valid_targets[randi() % valid_targets.size()]]
	
	execute_current_turn_action(target, BattleActions.Actions.ATTACK)

func start_targeting(action_type, action_data = null):
	targeting_system.start_targeting(get_current_turn_actor(), data.enemies, data.characters, action_type, action_data)

func _on_targets_selected(targets: Array):
	await execute_current_turn_action(
		targets,
		targeting_system.action_type,
		targeting_system.action_data
	)

	targeting_system.cancel()

func cancel_targeting():
	targeting_system.cancel()
	battle_scene._show_command_menu(get_current_turn_actor())

func execute_current_turn_action(targets : Array, battle_action : BattleActions.Actions, param = null):
	var current_actor = get_current_turn_actor()
	
	if current_actor is Character:
		await execute_player_action(current_actor, targets, battle_action, param)
	else:
		await execute_enemy_action(current_actor, targets, battle_action)
	
	check_battle_end()
	
	if GameManager.game_state.current_mode == GameState.Mode.BATTLE:
		await next_turn()

func execute_player_action(character : Character, targets : Array, battle_action : BattleActions.Actions, param = null):
	match battle_action:
		BattleActions.Actions.ATTACK:
			if targets.size() > 0:
				await attack(character, targets)
				
		BattleActions.Actions.DEFEND:
			await defend()
			
		BattleActions.Actions.SKILL:
			if param is Skill:
				await use_skill(character, param, targets)
				
		BattleActions.Actions.ITEM:
			if param is Item:
				await use_item(param, targets)
		_:
			print("Should Not Happen")
			
func execute_enemy_action(enemy : Enemy, targets : Array, battle_action : BattleActions.Actions, param = null):
	match battle_action:
		BattleActions.Actions.ATTACK:
			if targets.size() > 0:
				attack(enemy, targets)

func attack(attacker: BattleActor, targets: Array):	
	for target in targets:
		var damage = attacker.deal_damage()
		target.take_damage(damage)

		var sprite = battle_scene._find_sprite_for_actor(target)
		
		if sprite:
			BattleVFX.show_floating_text(sprite, str(damage), Color.RED)
			if target.is_dead():
				BattleVFX.fade_out_node(sprite)

	await battle_scene.wait(0.5)
		
func defend():
	print("Do Nothing")

func use_skill(user: BattleActor, skill: Skill, targets: Array):
	
	if user.current_resource < skill.resource_cost:
		return
		
	user.use_resource(skill.resource_cost);
	
	var color = null;
	
	for target in targets:
		if skill.effect_type == EffectTypes.Types.DAMAGE:
			target.take_damage(skill.effect_value)
			color = Color.RED
		if skill.effect_type == EffectTypes.Types.HEAL:
			target.heal(skill.effect_value)
			color = Color.GREEN
		if skill.effect_type == EffectTypes.Types.RESSOURCE_RECOVERY:
			print("Not Handle yet")

		var sprite = battle_scene._find_sprite_for_actor(target)
		if sprite:	
			BattleVFX.show_floating_text(sprite, str(abs(skill.effect_value)), color)
			if target.is_dead() and skill.effect_value > 0:
				BattleVFX.fade_out_node(sprite)

	await battle_scene.wait(1)
	
func use_item(item: Item, targets: Array):
		
	if InventoryManager.remove(item):	
		var color = null;
		
		for target in targets:
			if item.effect_type == EffectTypes.Types.DAMAGE:
				target.take_damage(item.effect_value)
				color = Color.RED
			if item.effect_type == EffectTypes.Types.HEAL:
				target.heal(item.effect_value)
				color = Color.GREEN
			if item.effect_type == EffectTypes.Types.RESSOURCE_RECOVERY:
				print("Not Handle yet")

			var sprite = battle_scene._find_sprite_for_actor(target)
			if sprite:	
				BattleVFX.show_floating_text(sprite, str(abs(item.effect_value)), color)
				if target.is_dead() and item.effect_value > 0:
					BattleVFX.fade_out_node(sprite)

		await battle_scene.wait(1)

func check_battle_end():
	if data.enemies.all(func(enemy): return enemy.is_dead()):
		print("🎉 Victory!")
		end_battle()
	elif data.characters.all(func(character): return character.is_dead()):
		print("💀 Defeat! Game Over.")
		end_battle()
