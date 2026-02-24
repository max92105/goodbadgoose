class_name BattleManager
extends Node
## Central coordinator for battle flow and state management
## Uses sequencer for presentation, delegates to subsystems for logic

signal battle_ready
signal battle_complete(victory: bool, rewards: Dictionary)
signal turn_actor_ready(actor: BattleActor)
signal targeting_started(target_type)
signal targeting_canceled()

# Core Systems
var state_machine: BattleStateMachine
var turn_manager: TurnManager
var config: BattleConfig
var targeting_system: TargetingSystem
var action_executor: ActionExecutor
var sequencer: BattleSequencer

# Scene Reference
var battle_scene: Node = null

func _init():
	state_machine = BattleStateMachine.new()
	add_child(state_machine)
	
	action_executor = ActionExecutor.new()
	add_child(action_executor)
	
	state_machine.state_entered.connect(_on_state_entered)

## Register the battle scene and create sequencer
func register_battle_scene(scene: Node) -> void:
	battle_scene = scene
	sequencer = BattleSequencer.new(scene)
	
	add_child(sequencer)
	
	print("[BattleManager] Scene registered with sequencer")
	battle_ready.emit()

## Initialize battle with data
func initialize(battle_config: BattleConfig) -> void:
	config = battle_config
	
	# Create turn manager with all actors
	turn_manager = TurnManager.create(config.characters + config.enemies)
	
	# Setup targeting system
	targeting_system = TargetingSystem.new()
	targeting_system.targeting_started.connect(func(type): targeting_started.emit(type))
	targeting_system.targeting_canceled.connect(_on_targeting_canceled)
	targeting_system.target_confirmed.connect(_on_targets_confirmed)
	
	print("[BattleManager] Battle initialized with %d characters, %d enemies" % [config.characters.size(), config.enemies.size()])

## Start the battle sequence
func start_battle() -> void:
	Globals.game_manager._game_state._current_mode = GameState.States.BATTLE
	
	# Play battle music
	if config.battle_music:
		Globals.event_bus.music_change_requested.emit(config.battle_music.resource_path, 1.0, -30)

	# Intro state
	state_machine.change_state(BattleStateMachine.BattleState.INTRO)
	await Globals.get_tree().create_timer(0.5).timeout
	
	# Start first turn
	next_turn()

## Advance to next actor's turn
func next_turn() -> void:
	turn_manager.advance_to_next_turn()
	state_machine.change_state(BattleStateMachine.BattleState.TURN_START)
	
	var actor = turn_manager.current_turn.actor
	print("[BattleManager] Turn: %s (HP: %d/%d)" % [actor.display_name, actor.current_hp, actor.max_hp])
	
	# Process START_OF_TURN status effects
	await _process_turn_status_effects(actor, TriggerType.Types.START_OF_TURN)
	
	# Check if actor died from status effects (e.g., poison)
	if actor.is_dead():
		state_machine.change_state(BattleStateMachine.BattleState.TURN_END)
		return
	
	Globals.event_bus.turn_started.emit(actor)
	turn_actor_ready.emit(actor)
	
	# Route to appropriate input handler
	if actor is Character:
		state_machine.change_state(BattleStateMachine.BattleState.PLAYER_INPUT)
	else:
		await _handle_enemy_turn(actor)

## AI-controlled enemy turn
func _handle_enemy_turn(enemy: Enemy) -> void:
	state_machine.change_state(BattleStateMachine.BattleState.ENEMY_THINKING)
	
	# Simulate thinking time
	await Globals.get_tree().create_timer(0.8).timeout
	
	# Simple AI: attack random living character
	var valid_targets = config.characters.filter(func(c): return c.is_alive())
	if valid_targets.is_empty():
		await check_battle_end()
		return
	
	var target = valid_targets.pick_random()
	await execute_action(BattleActions.Actions.ATTACK, [target])

## Handle state machine transitions
func _on_state_entered(state: BattleStateMachine.BattleState) -> void:
	match state:
		BattleStateMachine.BattleState.TURN_END:
			var actor = turn_manager.current_turn.actor
			
			# Process END_OF_TURN status effects
			await _process_turn_status_effects(actor, TriggerType.Types.END_OF_TURN)
			
			# Tick down durations
			var expired = action_executor.tick_status_effects(actor)
			for status in expired:
				print("[BattleManager] Status expired: %s on %s" % [status.resource_name, actor.display_name])
			
			await Globals.get_tree().create_timer(0.3).timeout
			
			# Check for battle end conditions
			if not await check_battle_end():
				next_turn()

func _process_turn_status_effects(actor: BattleActor, trigger: TriggerType.Types) -> void:
	var effect_results = action_executor.process_status_effects(actor, trigger)
	
	if effect_results.size() > 0:
		var trigger_name = "START" if trigger == TriggerType.Types.START_OF_TURN else "END"
		print("[BattleManager] Processing %d %s_OF_TURN effects for %s" % [
			effect_results.size(), trigger_name, actor.display_name
		])
		await sequencer.sequence_status_effects(effect_results)

## Request an action from player input
func request_action(action_type: BattleActions.Actions, action_data = null) -> void:
	if not state_machine.can_trigger_action():
		push_warning("[BattleManager] Cannot trigger action in state: %s" % state_machine.current_state)
		return
	
	match action_type:
		BattleActions.Actions.ATTACK, BattleActions.Actions.SKILL, BattleActions.Actions.ITEM:
			# Enter targeting mode
			state_machine.change_state(BattleStateMachine.BattleState.TARGETING)
			
			var current_actor = turn_manager.current_turn.actor
			targeting_system.start_targeting(
				current_actor,
				config.enemies,
				config.characters,
				action_type,
				action_data
			)
		
		BattleActions.Actions.DEFEND:
			# Defend doesn't require targeting
			await execute_action(action_type, [turn_manager.current_turn.actor])

## Called when targeting system confirms targets
func _on_targets_confirmed(targets: Array) -> void:
	await execute_action(
		targeting_system.action_type,
		targets,
		targeting_system.action_data
	)
	
	targeting_system.reset()

## Called when player cancels targeting
func _on_targeting_canceled() -> void:
	if state_machine.current_state == BattleStateMachine.BattleState.TARGETING:
		state_machine.change_state(BattleStateMachine.BattleState.PLAYER_INPUT)

## Execute an action and present it
func execute_action(action_type: BattleActions.Actions, targets: Array, action_data = null) -> void:
	state_machine.change_state(BattleStateMachine.BattleState.ACTION_EXECUTING)
	
	var actor = turn_manager.current_turn.actor
	
	match action_type:
		BattleActions.Actions.ATTACK:
			var result = action_executor.execute_attack(actor, targets)
			await sequencer.sequence_attack(result)
		
		BattleActions.Actions.SKILL:
			if action_data is Skill:
				var result = action_executor.execute_skill(actor, action_data, targets)
				if not result.get("failed", false):
					await sequencer.sequence_skill(result, action_data)
				else:
					push_warning("[BattleManager] Skill failed: %s" % action_data.name)
		
		BattleActions.Actions.ITEM:
			if action_data is Item:
				if Globals.inventory_manager.remove(action_data):
					var result = action_executor.execute_item(action_data, targets)
					await sequencer.sequence_item(result, action_data)
				else:
					push_warning("[BattleManager] Item not available: %s" % action_data.name)
		
		BattleActions.Actions.DEFEND:
			var result = action_executor.execute_defend(actor)
			await sequencer.sequence_defend(result)
	
	# Move to turn end
	state_machine.change_state(BattleStateMachine.BattleState.TURN_END)

## Check if battle has ended
func check_battle_end() -> bool:
	var all_enemies_dead = config.enemies.all(func(e): return e.is_dead())
	var all_players_dead = config.characters.all(func(c): return c.is_dead())
	
	if all_enemies_dead:
		state_machine.change_state(BattleStateMachine.BattleState.VICTORY)
		await _handle_victory()
		return true
	
	if all_players_dead:
		state_machine.change_state(BattleStateMachine.BattleState.DEFEAT)
		await _handle_defeat()
		return true
	
	return false

## Handle victory sequence
func _handle_victory() -> void:
	print("[BattleManager] 🎉 Victory!")
	
	var battle_reward = RewardSystem.generate_rewards(config.enemies)
	
	# Stop battle music
	Globals.event_bus.music_change_requested.emit("", 1.5)
	
	# Emit completion
	battle_complete.emit(true, battle_reward)
	
	# Aplly reward
	RewardSystem.apply_rewards(battle_reward, config.characters)

## Handle defeat sequence
func _handle_defeat() -> void:
	print("[BattleManager] 💀 Defeat!")
	
	# Stop battle music
	Globals.event_bus.music_change_requested.emit("", 1.5)
	
	# Emit completion
	battle_complete.emit(false, {})

## Force end battle (for testing/debugging)
func end_battle() -> void:
	if state_machine.current_state == BattleStateMachine.BattleState.VICTORY:
		return
	
	state_machine.change_state(BattleStateMachine.BattleState.VICTORY)
	await _handle_victory()

## Cleanup
func _exit_tree() -> void:
	if targeting_system:
		targeting_system.queue_free()
	
	sequencer = null
	battle_scene = null
