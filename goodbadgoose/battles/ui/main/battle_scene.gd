extends Control

@onready var character_hud_container = $CharacterHUDContainer
@onready var sprite_layer: Node2D = $SpriteLayer
@onready var vfx_layer: Node2D = $SpriteLayer/VfxLayer

var enemy_slots: Array = []
var player_slots: Array = []
var command_menu: CommandMenu


func _ready():
	print("[BattleScene] Starting battle")

	# Hide map and player
	if Globals.exploration_manager.current_map:
		Globals.exploration_manager.current_map.visible = false
	if Globals.exploration_manager.player:
		Globals.exploration_manager.player.visible = false
	
	$Camera2D.make_current()
	
	Globals.vfx_service.set_layer(vfx_layer)
	
	# Register scene (no vfx parameter)
	Globals.battle_manager.register_battle_scene(self)

	# Connect signals
	Globals.battle_manager.turn_actor_ready.connect(_on_turn_actor_ready)
	Globals.battle_manager.targeting_started.connect(_on_targeting_started)
	Globals.battle_manager.targeting_system.targeting_canceled.connect(_on_targeting_canceled)
	Globals.battle_manager.battle_complete.connect(_on_battle_complete)
	
	# Setup visuals
	_setup_battle_visuals()
	
	# Start battle
	Globals.battle_manager.start_battle()
	
	set_process_unhandled_input(true)

## Setup all battle visuals in one place
func _setup_battle_visuals() -> void:
	_show_background()
	_load_slot_layout()
	_spawn_characters()
	_spawn_enemies()

func _on_turn_actor_ready(actor: BattleActor) -> void:
	update_character_panels(Globals.battle_manager.config.characters)

	if actor.is_enemy:
		return
		
	_show_command_menu(actor)

func _on_battle_complete(victory: bool, rewards: BattleReward) -> void:
	if victory:
		await _display_victory_screen(rewards)
	
	# Restore map visibility
	if Globals.exploration_manager.current_map:
		Globals.exploration_manager.current_map.visible = true
	if Globals.exploration_manager.player:
		Globals.exploration_manager.player.visible = true
	
	# Return to exploration state
	Globals.game_manager._game_state._current_state = GameState.States.EXPLORATION
	Globals.game_manager.enter_exploration()

func _show_background() -> void:
	var bg_path = Globals.battle_manager.config.background_path
	if bg_path != "":
		var texture = load(bg_path)
		if texture:
			$BattleBackground.texture = texture

func _load_slot_layout() -> void:
	var layout_path = Globals.battle_manager.config.slot_layout_path

	if not ResourceLoader.exists(layout_path):
		push_warning("[BattleScene] No slot layout found at: " + layout_path)
		return

	var layout_scene = load(layout_path).instantiate()
	sprite_layer.add_child(layout_scene)

	enemy_slots.clear()
	player_slots.clear()

	# Collect slots
	for slot in layout_scene.get_children():
		if slot is EnemySlot:
			enemy_slots.append(slot)
		elif slot is CharacterSlot:
			player_slots.append(slot)
	
	print("[BattleScene] Loaded %d enemy slots, %d player slots" % [enemy_slots.size(), player_slots.size()])

func _spawn_characters() -> void:
	var characters = Globals.battle_manager.config.characters
	var slot_count = min(player_slots.size(), characters.size())
	
	for i in range(slot_count):
		var actor: Character = characters[i]
		var slot = player_slots[i]
		
		var sprite = _create_actor_sprite(actor, slot, true)
		if sprite:
			sprite.clicked.connect(func(clicked_actor: BattleActor): _on_ally_clicked(clicked_actor))

func _spawn_enemies() -> void:
	var enemies = Globals.battle_manager.config.enemies
	var used_slots: Array = []
	
	for enemy in enemies:
		var slot = _find_compatible_slot(enemy, used_slots)
		if not slot:
			push_warning("[BattleScene] No available slot for enemy: " + enemy.display_name)
			continue

		var sprite = _create_actor_sprite(enemy, slot, false)
		if sprite:
			sprite.clicked.connect(func(clicked_actor: BattleActor): _on_enemy_clicked(clicked_actor))
			sprite.set_targetable(false)
		
		used_slots.append(slot)

## Create and position an actor sprite
func _create_actor_sprite(actor: BattleActor, slot: Node2D, is_player: bool) -> BattleActorSprite:
	if not actor.battle_sprite_scene:
		push_error("[BattleScene] No battle sprite scene for: " + actor.display_name)
		return null
	
	# Create container
	var container := Node2D.new()
	container.position = sprite_layer.to_local(slot.global_position)
	container.set_meta("battle_actor", actor)
	sprite_layer.add_child(container)
	
	# Instantiate sprite
	var sprite_scene = load(actor.battle_sprite_scene)
	if not sprite_scene:
		push_error("[BattleScene] Failed to load sprite scene: " + actor.battle_sprite_scene)
		return null
	
	var sprite = sprite_scene.instantiate() as BattleActorSprite
	if not sprite:
		push_error("[BattleScene] Sprite is not BattleActorSprite: " + actor.battle_sprite_scene)
		return null
	
	sprite.set_battle_actor(actor)
	sprite.add_to_group("battle_actor_sprites")
	sprite.name = actor.display_name.replace(" ", "")
	container.add_child(sprite)
	
	# Face correct direction
	if sprite.animator:
		sprite.animator.set_flip_h(not is_player)
	
	return sprite

func _find_compatible_slot(enemy: Enemy, used_slots: Array) -> Node2D:
	for enemy_slot in enemy_slots:
		if enemy_slot.size == enemy.size and not used_slots.has(enemy_slot):
			return enemy_slot
	return null

## Find sprite for a battle actor
func _find_sprite_for_actor(actor: BattleActor) -> BattleActorSprite:
	for node in sprite_layer.get_children():
		# Check container's meta
		if node.has_meta("battle_actor") and node.get_meta("battle_actor") == actor:
			# Find BattleActorSprite child
			for child in node.get_children():
				if child is BattleActorSprite:
					return child
	
	push_warning("[BattleScene] Could not find sprite for: " + actor.display_name)
	return null

func update_character_panels(characters: Array) -> void:
	var existing_panels := {}
	
	# Map existing panels
	for panel in character_hud_container.get_children():
		if panel is CharacterHUD:
			existing_panels[panel.character_name] = panel

	var seen_characters := []

	# Update or create panels
	for character in characters:
		var panel: CharacterHUD = existing_panels.get(character.name)

		if not panel:
			panel = load(SceneRegistry.CHARACTER_HUD_SCENE).instantiate() as CharacterHUD
			if not panel:
				push_error("[BattleScene] Failed to create CharacterHUD!")
				continue
			character_hud_container.add_child(panel)
		
		panel.initialize(character)
		seen_characters.append(character.name)

	# Cleanup old panels
	for panel in character_hud_container.get_children():
		if panel is CharacterHUD and not seen_characters.has(panel.character_name):
			panel.queue_free()

func clear_character_panels() -> void:
	for panel in character_hud_container.get_children():
		if panel is CharacterHUD:
			panel.queue_free()

func _show_command_menu(actor: Character) -> void:	
	# Cleanup existing menu
	if command_menu:
		command_menu.queue_free()
		command_menu = null
	
	if not (actor is Character):
		return
	
	var sprite = _find_sprite_for_actor(actor)
	if not sprite:
		push_warning("[BattleScene] Could not find sprite for actor: " + actor.display_name)
		return
	
	# Instantiate menu
	command_menu = load(SceneRegistry.COMMAND_MENU_SCENE).instantiate()
	add_child(command_menu)
	
	# Position above sprite
	command_menu.global_position = sprite.global_position + Vector2(-72, -10)
	
	# Fade in
	command_menu.modulate.a = 0.0
	var tween = create_tween()
	tween.tween_property(command_menu, "modulate:a", 1.0, 0.1)
	
	# Connect signals
	_connect_command_menu_signals()

func _connect_command_menu_signals() -> void:
	command_menu.command_selected.connect(_on_command_selected)
	command_menu.skill_selected.connect(_on_skill_selected)
	command_menu.item_selected.connect(_on_item_selected)

func _on_command_selected(cmd: String) -> void:
	print("[BattleScene] Command selected: " + cmd)
	
	match cmd:
		"Attack":
			_close_command_menu()
			Globals.battle_manager.request_action(BattleActions.Actions.ATTACK)
		
		"Defend":
			_close_command_menu()
			Globals.battle_manager.request_action(BattleActions.Actions.DEFEND)
		
		"Skill":
			var current_actor = Globals.battle_manager.turn_manager.current_turn.actor
			if current_actor and current_actor.skills and current_actor.skills.size() > 0:
				command_menu.show_skills_for_actor(current_actor)
			else:
				push_warning("[BattleScene] No skills available for " + current_actor.display_name)
		
		"Item":
			command_menu.show_items()
		
		"Run":
			_close_command_menu()
			Globals.battle_manager.end_battle()

func _on_skill_selected(skill: Skill) -> void:
	_close_command_menu()
	Globals.battle_manager.request_action(BattleActions.Actions.SKILL, skill)

func _on_item_selected(item: Item) -> void:
	_close_command_menu()
	Globals.battle_manager.request_action(BattleActions.Actions.ITEM, item)

func _close_command_menu() -> void:
	if command_menu:
		command_menu.queue_free()
		command_menu = null

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mouse_event = event as InputEventMouseButton
		if mouse_event.button_index == MOUSE_BUTTON_RIGHT and mouse_event.pressed:
			if Globals.battle_manager.state_machine.can_cancel():
				Globals.battle_manager.targeting_system.cancel()

func _on_targeting_started(target_type) -> void:
	print("[BattleScene] Targeting started: " + str(target_type))
	
	# Enable/disable targeting for all sprites
	for sprite in get_tree().get_nodes_in_group("battle_actor_sprites"):
		if not sprite.has_method("set_targetable"):
			continue
		
		var actor = _get_actor_from_sprite(sprite)
		if not actor:
			continue
		
		var should_target = _should_be_targetable(actor)
		sprite.set_targetable(should_target)

func _on_targeting_canceled() -> void:
	print("[BattleScene] Targeting canceled")
	
	# Disable all targeting
	for sprite in get_tree().get_nodes_in_group("battle_actor_sprites"):
		if sprite.has_method("set_targetable"):
			sprite.set_targetable(false)
	
	# Re-show command menu if in player input state
	if Globals.battle_manager.state_machine.current_state == BattleStateMachine.BattleState.PLAYER_INPUT:
		var current_actor = Globals.battle_manager.turn_manager.current_turn.actor
		if current_actor is Character:
			_show_command_menu(current_actor)

func _get_actor_from_sprite(sprite: Node) -> BattleActor:
	# Try sprite method
	if sprite.has_method("get_battle_actor"):
		return sprite.get_battle_actor()
	
	# Try sprite property
	if sprite.get("_battle_actor"):
		return sprite.get("_battle_actor")
	
	# Try parent container meta
	if sprite.get_parent() and sprite.get_parent().has_meta("battle_actor"):
		return sprite.get_parent().get_meta("battle_actor")
	
	return null

func _should_be_targetable(actor: BattleActor) -> bool:
	if not Globals.battle_manager.targeting_system:
		return false
	
	var target_type = Globals.battle_manager.targeting_system.current_type
	
	match target_type:
		TargetingSystem.TargetTypes.ENEMY:
			return actor.is_enemy and actor.is_alive()
		TargetingSystem.TargetTypes.ALLY:
			return not actor.is_enemy and actor.is_alive()
		TargetingSystem.TargetTypes.FAINTED_ALLY:
			return not actor.is_enemy and actor.is_dead()
		TargetingSystem.TargetTypes.SELF:
			return actor.is_alive()
		_:
			return false

func _on_enemy_clicked(enemy: Enemy) -> void:
	if not Globals.battle_manager.targeting_system or not Globals.battle_manager.targeting_system.is_targeting:
		return
	
	Globals.battle_manager.targeting_system.handle_click(enemy)

func _on_ally_clicked(character: Character) -> void:
	if not Globals.battle_manager.targeting_system or not Globals.battle_manager.targeting_system.is_targeting:
		return
	
	Globals.battle_manager.targeting_system.handle_click(character)

func _display_victory_screen(rewards: BattleReward) -> void:
	clear_character_panels()
	
	var victory_screen = load(SceneRegistry.VICTORY_SCREEN).instantiate()
	Globals.game_manager.add_child_to_gui(victory_screen)
	
	victory_screen.show_results(rewards, Globals.battle_manager.config.characters)
	
	await victory_screen.continue_pressed
	victory_screen.queue_free()

## Helper for awaiting time (used by sequencer)
func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout
