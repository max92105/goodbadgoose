extends Node

var battle_scene: Node = null

var battle_data := {}
var turn_manager: TurnManager

var players: Array = []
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
	players = battle_data.get("players", [])
	enemies = battle_data.get("enemies", [])

	turn_manager = TurnManager.new()
	turn_manager.setup_turn_order(players + enemies)

	GameManager.change_ui_scene(SceneRegistry.BATTLE_SCREEN)

func get_current_turn_actor():
	return turn_manager.current_turn.actor

func advance_turn():
	return turn_manager.get_next_turn()

func next_turn():
	var actor = advance_turn().actor
	print("[BattleManager] It's now ", actor.name, "’s turn")

	if actor is Character:
		battle_scene._show_command_menu(actor)
	else:
		await enemy_take_turn(actor)

func enemy_take_turn(enemy: Enemy):
	var enemy_sprite = battle_scene._find_sprite_for_actor(enemy)
	if enemy_sprite:
		BattleVFX.show_floating_text(enemy_sprite, "...", Color.GRAY)

	await battle_scene.wait(1.0)

	var targets = players.filter(func(p): return not p.is_dead())
	if targets.is_empty():
		check_battle_end()
		return

	var target: Character = targets[randi() % targets.size()]
	var damage = randi_range(5, 15)
	target.take_damage(damage)

	var target_sprite = battle_scene._find_sprite_for_actor(target)
	if target_sprite:
		BattleVFX.show_floating_text(target_sprite, str(damage), Color.ORANGE)

	if target.is_dead() and target_sprite:
		BattleVFX.fade_out_node(target_sprite)

	await battle_scene.wait(0.5)
	check_battle_end()
	if GameManager.game_state.current_mode == GameState.Mode.BATTLE:
		await next_turn()

func player_attack_target(attacker: Character, target: Enemy):
	var damage = randi_range(10, 25)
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

func player_use_skill(user: Character, skill: Skill, targets: Array):
	for target in targets:
		var value = skill.power
		if value < 0:
			target.heal(-value)
		else:
			target.take_damage(value)

		var sprite = battle_scene._find_sprite_for_actor(target)
		if sprite:
			var color = Color.RED
			BattleVFX.show_floating_text(sprite, str(abs(value)), color)

			if target.is_dead() and value > 0:
				BattleVFX.fade_out_node(sprite)

	await battle_scene.wait(0.5)
	check_battle_end()
	if GameManager.game_state.current_mode == GameState.Mode.BATTLE:
		await next_turn()

func check_battle_end():
	if enemies.all(func(e): return e.is_dead()):
		print("🎉 Victory!")
		end_battle()
	elif players.all(func(p): return p.is_dead()):
		print("💀 Defeat! Game Over.")
		end_battle()

func end_battle():
	if MapManager.current_map:
		MapManager.current_map.visible = true
	if MapManager.player:
		MapManager.player.visible = true

	GameManager.game_state.current_mode = GameState.Mode.EXPLORATION
	GameManager.enter_exploration()
