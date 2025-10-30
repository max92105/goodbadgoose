class_name BattleManager extends Node

var battle_scene: Node = null

var turn_manager: TurnManager
var data: BattleData
var targeting_system: TargetingSystem
var battle_vfx: BattleVFX
var action_executor: ActionExecutor
var presenter: BattlePresenter

func _init():
	battle_vfx = BattleVFX.new()
	action_executor = ActionExecutor.new()
	add_child(action_executor)

func register_battle_scene(scene: Node):
	battle_scene = scene
	var layer: Node = battle_scene.get_node_or_null("SpriteLayer/VfxLayer")
	battle_vfx.set_parent(layer if layer != null else battle_scene)
	
	# Create presenter
	presenter = BattlePresenter.new(battle_scene, battle_vfx)
	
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
	
	if data.battle_music:
		Globals.event_bus.music_change_requested.emit(data.battle_music.resource_path, 0.1)
	
	next_turn()

func end_battle():
	var battle_reward = RewardSystem.generate_rewards(data.enemies)
	
	Globals.event_bus.music_change_requested.emit("", 1.5)
	
	await display_victory_screen(battle_reward)
	
	RewardSystem.apply_rewards(battle_reward, data.characters)

	Globals.game_manager.game_state.current_mode = GameState.Mode.EXPLORATION
		
	if Globals.map_manager.current_map:
		Globals.map_manager.current_map.visible = true
	if Globals.map_manager.player:
		Globals.map_manager.player.visible = true
	
	Globals.game_manager.enter_exploration()
	
func display_victory_screen(battle_reward: BattleReward):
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
	
	print("[BattleManager] It's now ", actor.name, "'s turn")

	await battle_scene.update_character_panels(data.characters)

	if actor is Character:
		start_character_turn(actor)	
	else:
		start_enemy_turn(actor)

func start_character_turn(actor: BattleActor):
	battle_scene._show_command_menu(actor)
	
func start_enemy_turn(actor: BattleActor):
	var enemy_sprite = battle_scene._find_sprite_for_actor(actor)
	if enemy_sprite:
		battle_vfx.show_floating_text(enemy_sprite, "Preparing an attack!", Color.WHITE_SMOKE)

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

func execute_current_turn_action(targets: Array, battle_action: BattleActions.Actions, param = null):
	var current_actor = get_current_turn_actor()
	
	if current_actor is Character:
		await execute_player_action(current_actor, targets, battle_action, param)
	else:
		await execute_enemy_action(current_actor, targets, battle_action)
	
	check_battle_end()
	
	if Globals.game_manager.game_state.current_mode == GameState.Mode.BATTLE:
		await next_turn()

func execute_player_action(character: Character, targets: Array, battle_action: BattleActions.Actions, param = null):
	match battle_action:
		BattleActions.Actions.ATTACK:
			if targets.size() > 0:
				await _execute_attack(character, targets)
				
		BattleActions.Actions.DEFEND:
			await _execute_defend(character)
			
		BattleActions.Actions.SKILL:
			if param is Skill:
				await _execute_skill(character, param, targets)
				
		BattleActions.Actions.ITEM:
			if param is Item:
				await _execute_item(param, targets)
		_:
			print("[BattleManager] Unknown action")
			
func execute_enemy_action(enemy: Enemy, targets: Array, battle_action: BattleActions.Actions):
	match battle_action:
		BattleActions.Actions.ATTACK:
			if targets.size() > 0:
				await _execute_attack(enemy, targets)

func _execute_attack(attacker: BattleActor, targets: Array):
	var result = action_executor.execute_attack(attacker, targets)
	
	await presenter.present_attack(result)

func _execute_defend(actor: BattleActor):
	var result = action_executor.execute_defend(actor)

func _execute_skill(user: BattleActor, skill: Skill, targets: Array):
	var result = action_executor.execute_skill(user, skill, targets)
	
	if result.get("failed", false):
		print("[BattleManager] Skill failed: ", result.reason)
		return

	await presenter.present_skill(result, skill)

func _execute_item(item: Item, targets: Array):
	if not Globals.inventory_manager.remove(item):
		print("[BattleManager] Item not available")
		return
	
	var result = action_executor.execute_item(item, targets)
	
	await presenter.present_item(result)

func check_battle_end():
	if data.enemies.all(func(enemy): return enemy.is_dead()):
		print("🎉 Victory!")
		Globals.game_manager.game_state.current_mode = GameState.Mode.VICTORY
		end_battle()
	elif data.characters.all(func(character): return character.is_dead()):
		print("💀 Defeat! Game Over.")
		Globals.game_manager.game_state.current_mode = GameState.Mode.DEFEAT
		end_battle()
