class_name BattleManager extends Node

var battle_scene: Node = null

var turn_manager: TurnManager
var data: BattleData
var targeting_system: TargetingSystem
var battle_VFX: BattleVFX

func _init():
	battle_VFX = BattleVFX.new()

func register_battle_scene(scene: Node):
	battle_scene = scene
	var layer: Node = battle_scene.get_node_or_null("SpriteLayer/VfxLayer")
	battle_VFX.set_parent(layer if layer != null else battle_scene)
	
func initialize(battle_data: BattleData):
		data = battle_data
		
		turn_manager = TurnManager.create(data.characters + data.enemies)
		targeting_system = TargetingSystem.new()
		targeting_system.target_confirmed.connect(_on_targets_selected)

func start():
	if Globals.map_manager.current_map:
		Globals.map_manager.current_map.visible = false
	if Globals.map_manager.player:
		Globals.map_manager.player.visible = false

	Globals.game_manager.game_state.current_mode = GameState.Mode.BATTLE
	
	next_turn()

func end_battle():
	var battle_reward = RewardSystem.generate_rewards(data.enemies)
	
	await display_victory_screen(battle_reward)
	
	RewardSystem.apply_rewards(battle_reward, data.characters)

	Globals.game_manager.game_state.current_mode = GameState.Mode.EXPLORATION
		
	if Globals.map_manager.current_map:
		Globals.map_manager.current_map.visible = true
	if Globals.map_manager.player:
		Globals.map_manager.player.visible = true
		
	Globals.game_manager.enter_exploration()
	
func display_victory_screen(battle_reward : BattleReward):

	battle_scene.clear_character_panels()
		
	var victory_screen = load(SceneRegistry.VICTORY_SCREEN).instantiate()
	Globals.game_manager.add_child_to_gui(victory_screen)
	
	victory_screen.show_results(battle_reward, data.characters)	
	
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
		battle_VFX.show_floating_text(enemy_sprite, "Preparing an attack !", Color.WHITE_SMOKE)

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
	
	if Globals.game_manager.game_state.current_mode == GameState.Mode.BATTLE:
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
			
func execute_enemy_action(enemy : Enemy, targets : Array, battle_action : BattleActions.Actions):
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
			battle_VFX.show_floating_text(sprite, str(damage), Color.RED)
			if target.is_dead():
				battle_VFX.fade_out_node(sprite)

	await battle_scene.wait(0.5)
		
func defend():
	print("Do Nothing")

func use_skill(user: BattleActor, skill: Skill, targets: Array) -> void:
	# Resource check
	if user.current_resource < skill.resource_cost:
		return
	user.use_resource(skill.resource_cost)

	# Resolve scene nodes for caster & targets (filter out nulls)
	var caster_node: Node = battle_scene._find_sprite_for_actor(user)
	var target_nodes: Array[Node] = []
	for t in targets:
		var tn: Node = battle_scene._find_sprite_for_actor(t)
		if tn != null:
			target_nodes.append(tn)

	# --- VFX: cast once, then impact on all targets in parallel ---
	if skill.vfx != null and caster_node != null and target_nodes.size() > 0:
		# 1) Optional cast on the user (await its end so timing feels right)
		if skill.vfx.cast_scene != "" and skill.vfx.cast_scene != null:
			var cast_inst: Node = battle_VFX.play_one_shot(skill.vfx.cast_scene, caster_node)
			if cast_inst != null:
				await cast_inst.tree_exited

		# 2) Impacts on every target at the same time
		if skill.vfx.impact_scene != "" and skill.vfx.impact_scene != null:
			# Runs in parallel internally; returns after the last one finishes
			await battle_VFX.play_on_targets(skill.vfx.impact_scene, target_nodes, Vector2.ZERO)

	# --- Apply effects and show numbers ---
	var color: Color = Color.WHITE
	for target in targets:
		match skill.effect_type:
			EffectTypes.Types.DAMAGE:
				target.take_damage(skill.effect_value)
				color = Color.RED

			EffectTypes.Types.HEAL:
				target.heal(skill.effect_value)
				color = Color.GREEN

			EffectTypes.Types.RESSOURCE_RECOVERY:
				# Implement resource logic when ready
				# target.recover_resource(skill.effect_value)
				color = Color(0.25, 0.6, 1.0)

			_:
				pass

		# Floating text + optional fade behavior
		var sprite: Node = battle_scene._find_sprite_for_actor(target)
		if sprite != null:
			battle_VFX.show_floating_text(sprite, str(abs(skill.effect_value)), color)

			if skill.effect_type == EffectTypes.Types.DAMAGE and target.is_dead():
				battle_VFX.fade_out_node(sprite)

	# Pacing (optional)
	await battle_scene.wait(0.5)
	
func use_item(item: Item, targets: Array):
		
	if Globals.inventory_manager.remove(item):	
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
				battle_VFX.show_floating_text(sprite, str(abs(item.effect_value)), color)
				if target.is_dead() and item.effect_value > 0:
					battle_VFX.fade_out_node(sprite)

		await battle_scene.wait(1)

func check_battle_end():
	if data.enemies.all(func(enemy): return enemy.is_dead()):
		print("🎉 Victory!")
		end_battle()
	elif data.characters.all(func(character): return character.is_dead()):
		print("💀 Defeat! Game Over.")
		end_battle()
