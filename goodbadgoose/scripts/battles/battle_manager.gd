extends Node

var battle_scene: Node = null

var battle_data := {}
var turn_manager: TurnManager

var characters: Array = []
var enemies: Array = []

func register_battle_scene(scene: Node):
	battle_scene = scene

func start_battle(encounter_data: Dictionary):
	if MapManager.current_map:
		MapManager.current_map.visible = false
	if MapManager.player:
		MapManager.player.visible = false

	GameManager.game_state.current_mode = GameState.Mode.BATTLE

	battle_data = encounter_data
	characters = battle_data.get("characters", [])
	enemies = battle_data.get("enemies", [])

	turn_manager = TurnManager.new()
	turn_manager.setup_turn_order(characters + enemies)

	GameManager.change_ui_scene(SceneRegistry.BATTLE_SCREEN)

func get_current_turn_actor():
	return turn_manager.current_turn.actor

func advance_turn():
	return turn_manager.get_next_turn()

func next_turn():
	var actor = advance_turn().actor
	print("[BattleManager] It's now ", actor.name, "’s turn")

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

	var valid_targets = characters.filter(func(character): return not character.is_dead())

	var target = [valid_targets[randi() % valid_targets.size()]]
	
	execute_current_turn_action(target, BattleActions.Actions.ATTACK)

func execute_current_turn_action(targets : Array, battle_action : BattleActions.Actions, param = null):
	var current_actor = get_current_turn_actor()
	
	if current_actor is Character:
		execute_player_action(current_actor, targets, battle_action, param)
	else:
		execute_enemy_action(current_actor, targets, battle_action)

func execute_player_action(character : Character, targets : Array, battle_action : BattleActions.Actions, param = null):
	match battle_action:
		BattleActions.Actions.ATTACK:
			if targets.size() > 0:
				attack(character, targets)
				
		BattleActions.Actions.DEFEND:
			defend()
			
		BattleActions.Actions.ITEM:
			if param != null:
				#TODO
				print("player_use_item(character, param, targets)")
				
		BattleActions.Actions.SKILL:
			if param is Skill:
				use_skill(character, param, targets)
				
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
	
	check_battle_end()
	
	if GameManager.game_state.current_mode == GameState.Mode.BATTLE:
		await next_turn()
		
func defend():
	print("Do Nothing")
	check_battle_end()
	
	if GameManager.game_state.current_mode == GameState.Mode.BATTLE:
		await next_turn()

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

	await battle_scene.wait(0.5)
	check_battle_end()
	if GameManager.game_state.current_mode == GameState.Mode.BATTLE:
		await next_turn()

func check_battle_end():
	if enemies.all(func(e): return e.is_dead()):
		print("🎉 Victory!")
		end_battle()
	elif characters.all(func(p): return p.is_dead()):
		print("💀 Defeat! Game Over.")
		end_battle()

func end_battle():
	if MapManager.current_map:
		MapManager.current_map.visible = true
	if MapManager.player:
		MapManager.player.visible = true

	GameManager.game_state.current_mode = GameState.Mode.EXPLORATION
	GameManager.enter_exploration()
