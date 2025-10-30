class_name BattleManager extends Node

signal battle_ready
signal battle_complete(victory: bool, rewards: Dictionary)
signal turn_actor_ready(actor: BattleActor)
signal targeting_started(target_type)
signal targeting_canceled() 

var battle_scene: Node = null

var state_machine: BattleStateMachine
var turn_manager: TurnManager
var data: BattleData
var targeting_system: TargetingSystem
var battle_vfx: BattleVFX
var action_executor: ActionExecutor
var presenter: BattlePresenter

func _init():
	state_machine = BattleStateMachine.new()
	add_child(state_machine)
	
	action_executor = ActionExecutor.new()
	add_child(action_executor)
	
	state_machine.state_entered.connect(_on_state_entered)

func register_battle_scene(scene: Node, vfx: BattleVFX) -> void:
	battle_scene = scene
	presenter = BattlePresenter.new(scene, vfx)
	
	print("[BattleManager] Scene registered, emitting battle_ready")
	battle_ready.emit()

func initialize(battle_data: BattleData):
	data = battle_data
	
	turn_manager = TurnManager.create(data.characters + data.enemies)
	targeting_system = TargetingSystem.new()
	
	targeting_system.targeting_started.connect(func(type): targeting_started.emit(type))
	targeting_system.targeting_canceled.connect(func(): targeting_canceled.emit())
	
	if targeting_system:
		if not targeting_system.is_connected("target_confirmed", _on_targets_confirmed):
			targeting_system.target_confirmed.connect(_on_targets_confirmed)
		if not targeting_system.is_connected("targeting_canceled", _on_targeting_canceled):
			targeting_system.targeting_canceled.connect(_on_targeting_canceled)

func start_battle():
	Globals.game_manager.game_state.current_mode = GameState.Mode.BATTLE
	
	if data.battle_music:
		Globals.event_bus.music_change_requested.emit(data.battle_music.resource_path, 1.0)
	
	state_machine.change_state(BattleStateMachine.BattleState.INTRO)
	
	await Globals.get_tree().create_timer(0.5).timeout
	next_turn()

func next_turn():
	turn_manager.advance_to_next_turn()
	state_machine.change_state(BattleStateMachine.BattleState.TURN_START)
	
	var actor = turn_manager.current_turn.actor
	print("[BattleManager] Turn: %s" % actor.display_name)
	
	Globals.event_bus.turn_started.emit(actor)
	turn_actor_ready.emit(actor)
	
	if actor is Character:
		state_machine.change_state(BattleStateMachine.BattleState.PLAYER_INPUT)
	else:
		await _handle_enemy_turn(actor)

func _handle_enemy_turn(enemy: Enemy):
	state_machine.change_state(BattleStateMachine.BattleState.ENEMY_THINKING)
	
	await Globals.get_tree().create_timer(0.8).timeout
	
	var valid_targets = data.characters.filter(func(c): return c.is_alive())
	if valid_targets.is_empty():
		check_battle_end()
		return
	
	var target = valid_targets.pick_random()
	await execute_action(BattleActions.Actions.ATTACK, [target])

func _on_state_entered(state: BattleStateMachine.BattleState):
	match state:
		BattleStateMachine.BattleState.TURN_END:
			await Globals.get_tree().create_timer(0.3).timeout
			if not await check_battle_end():
				next_turn()

func request_action(action_type: BattleActions.Actions, action_data = null):
	if not state_machine.can_trigger_action():
		push_warning("[BattleManager] Cannot trigger action in current state")
		return
		
	match action_type:
		BattleActions.Actions.ATTACK, BattleActions.Actions.SKILL, BattleActions.Actions.ITEM:
			state_machine.change_state(BattleStateMachine.BattleState.TARGETING)
			var current_actor = turn_manager.current_turn.actor
			targeting_system.start_targeting(
				current_actor, 
				data.enemies, 
				data.characters, 
				action_type, 
				action_data
				)
				
		BattleActions.Actions.DEFEND:
			await execute_action(action_type, [turn_manager.current_turn.actor])

func _on_targets_confirmed(targets: Array):
	await execute_action(
		targeting_system.action_type,
		targets,
		targeting_system.action_data
	)
	
	targeting_system.reset()

func _on_targeting_canceled():
	if state_machine.current_state == BattleStateMachine.BattleState.TARGETING:
		state_machine.change_state(BattleStateMachine.BattleState.PLAYER_INPUT)

func execute_action(action_type: BattleActions.Actions, targets: Array, action_data = null):
	state_machine.change_state(BattleStateMachine.BattleState.ACTION_EXECUTING)
	
	var actor = turn_manager.current_turn.actor
	
	match action_type:
		BattleActions.Actions.ATTACK:
			var result = action_executor.execute_attack(actor, targets)
			await presenter.present_attack(result)
		
		BattleActions.Actions.SKILL:
			if action_data is Skill:
				var result = action_executor.execute_skill(actor, action_data, targets)
				if not result.get("failed", false):
					await presenter.present_skill(result, action_data)
		
		BattleActions.Actions.ITEM:
			if action_data is Item:
				if Globals.inventory_manager.remove(action_data):
					var result = action_executor.execute_item(action_data, targets)
					await presenter.present_item(result)
		
		BattleActions.Actions.DEFEND:
			var result = action_executor.execute_defend(actor)
			
	state_machine.change_state(BattleStateMachine.BattleState.TURN_END)

func check_battle_end() -> bool:
	var all_enemies_dead = data.enemies.all(func(e): return e.is_dead())
	var all_players_dead = data.characters.all(func(c): return c.is_dead())
	
	if all_enemies_dead:
		state_machine.change_state(BattleStateMachine.BattleState.VICTORY)
		await _handle_victory()
		return true
	elif all_players_dead:
		state_machine.change_state(BattleStateMachine.BattleState.DEFEAT)
		await _handle_defeat()
		return true
	
	return false

func _handle_victory():
	print("🎉 Victory!")
	
	var battle_reward = RewardSystem.generate_rewards(data.enemies)
	RewardSystem.apply_rewards(battle_reward, data.characters)
	
	Globals.event_bus.music_change_requested.emit("", 1.5)
	
	battle_complete.emit(true, battle_reward)

func _handle_defeat():
	print("💀 Defeat!")
	
	Globals.event_bus.music_change_requested.emit("", 1.5)
	
	battle_complete.emit(false, {})

func end_battle():
	if state_machine.current_state == BattleStateMachine.BattleState.VICTORY:
		return
	
	state_machine.change_state(BattleStateMachine.BattleState.VICTORY)
