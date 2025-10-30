extends Control

@onready var character_hud_container = $CharacterHUDContainer
@onready var sprite_layer: Node2D = $SpriteLayer
@onready var vfx_layer: Node2D = $SpriteLayer/VfxLayer

var enemy_slots: Array = []
var player_slots: Array = []
var command_menu: CommandMenu
var battle_vfx: BattleVFX

func _ready():
	print("[BattleScene] Starting battle")

	if Globals.map_manager.current_map:
		Globals.map_manager.current_map.visible = false
	if Globals.map_manager.player:
		Globals.map_manager.player.visible = false
	
	$Camera2D.make_current()
	
	battle_vfx = BattleVFX.new()
	battle_vfx.set_parent(vfx_layer)
	
	Globals.battle_manager.register_battle_scene(self, battle_vfx)

	Globals.battle_manager.turn_actor_ready.connect(_on_turn_actor_ready)
	Globals.battle_manager.targeting_started.connect(_on_targeting_started)
	Globals.battle_manager.targeting_canceled.connect(_on_targeting_canceled)
	Globals.battle_manager.battle_complete.connect(_on_battle_complete)
	
	# Setup visuals
	_show_background()
	_load_slot_layout()
	_spawn_characters()
	_spawn_enemies()
	
	Globals.battle_manager.start_battle()
	
	set_process_unhandled_input(true)

func _on_turn_actor_ready(actor: BattleActor) -> void:
	update_character_panels(Globals.battle_manager.data.characters)

	if actor.is_enemy:
		return
		
	_show_command_menu(actor)

func _on_battle_complete(victory: bool, rewards: BattleReward) -> void:
	if victory:
		await _display_victory_screen(rewards)
	
	# Show map and player again
	if Globals.map_manager.current_map:
		Globals.map_manager.current_map.visible = true
	if Globals.map_manager.player:
		Globals.map_manager.player.visible = true
	
	# Return to exploration mode
	Globals.game_manager.game_state.current_mode = GameState.Mode.EXPLORATION
	
	# Change back to map scene
	Globals.game_manager.enter_exploration()

func _show_background():
	var bg_path = Globals.battle_manager.data.background_path
	if bg_path != "":
		$BattleBackground.texture = load(bg_path)

func _load_slot_layout():
	var layout_path = Globals.battle_manager.data.slot_layout_path

	if ResourceLoader.exists(layout_path):
		var layout_scene = load(layout_path).instantiate()
		sprite_layer.add_child(layout_scene)

		enemy_slots.clear()
		player_slots.clear()

		for slot in layout_scene.get_children():
			if slot is EnemySlot:
				enemy_slots.append(slot)
			elif slot is CharacterSlot:
				player_slots.append(slot)
	else:
		print("[BattleScene] No slot layout found")

func _spawn_characters():
	for i in range(min(player_slots.size(), Globals.battle_manager.data.characters.size())):
		var actor: Character = Globals.battle_manager.data.characters[i]
		var container := Node2D.new()
		container.position = player_slots[i].global_position
		container.set_meta("battle_actor", actor)

		var character_sprite: Node2D = load(actor.battle_sprite_scene).instantiate()
		character_sprite.call("set_battle_actor", actor)
		character_sprite.add_to_group("battle_actor_sprites")
		character_sprite.clicked.connect(_on_ally_clicked)
		character_sprite.name = "CharacterSprite"
		character_sprite.call_deferred("face_right")
		container.add_child(character_sprite)
		
		sprite_layer.add_child(container)

func update_character_panels(characters: Array):
	var existing_panels := {}
	for panel in character_hud_container.get_children():
		if panel is CharacterHUD:
			existing_panels[panel.character_name] = panel

	var seen_characters := []

	for character in characters:
		var panel: CharacterHUD = existing_panels.get(character.name)

		if panel == null:
			panel = load(SceneRegistry.CHARACTER_HUD_SCENE).instantiate() as CharacterHUD
			if panel == null:
				push_error("Failed to cast to CharacterHUD!")
				continue
			
			panel.initialize(character)
			character_hud_container.add_child(panel)
		else:
			panel.initialize(character)

		seen_characters.append(character.name)

	# Cleanup
	for panel in character_hud_container.get_children():
		if panel is CharacterHUD and not seen_characters.has(panel.character_name):
			panel.queue_free()

func clear_character_panels():
	for panel in character_hud_container.get_children():
		if panel is CharacterHUD:
			panel.queue_free()

func _spawn_enemies():
	var used_slots: Array = []
	for i in range(Globals.battle_manager.data.enemies.size()):
		var enemy: Enemy = Globals.battle_manager.data.enemies[i]
		var slot = _find_compatible_slot(enemy, used_slots)
		if not slot:
			print("No available slot for enemy", enemy.name)
			continue

		var container := _create_enemy_sprite(enemy, slot)
		sprite_layer.add_child(container)
		container.position = sprite_layer.to_local(slot.global_position)
		used_slots.append(slot)

func _find_compatible_slot(enemy: Enemy, used_slots: Array) -> Node2D:
	for enemy_slot in enemy_slots:
		if enemy_slot.size == enemy.size and not used_slots.has(enemy_slot):
			return enemy_slot
	return null

func _create_enemy_sprite(enemy: Enemy, slot: Node2D) -> Node2D:
	var container := Node2D.new()
	container.position = slot.global_position
	container.set_meta("battle_actor", enemy)
	
	var enemy_sprite = load(enemy.battle_sprite_scene).instantiate()
	enemy_sprite.set_battle_actor(enemy)
	enemy_sprite.add_to_group("battle_actor_sprites")
	enemy_sprite.set_targetable(false)
	enemy_sprite.clicked.connect(_on_enemy_clicked)
	enemy_sprite.call_deferred("face_right")
	container.add_child(enemy_sprite)

	return container

func _find_sprite_for_actor(actor: BattleActor) -> BattleActorSprite:
	for node in sprite_layer.get_children():
		if node is BattleActorSprite and node.get("_battle_actor") == actor:
			return node

		if node.has_meta("battle_actor") and node.get_meta("battle_actor") == actor:
			if node is BattleActorSprite:
				return node
			for child in node.get_children():
				if child is BattleActorSprite:
					return child
			return node as BattleActorSprite
	return null

func _show_command_menu(actor: Character):	
	if command_menu:
		command_menu.queue_free()
		command_menu = null
	
	if not (actor is Character):
		return
	
	var sprite = _find_sprite_for_actor(actor)
	if not sprite:
		push_warning("[BattleScene] Could not find sprite for actor: ", actor.display_name)
		return
	
	
	command_menu = load(SceneRegistry.COMMAND_MENU_SCENE).instantiate()
	
	add_child(command_menu)
	
	command_menu.global_position = sprite.global_position + Vector2(-72, -10)
	
	command_menu.modulate.a = 0.0
	var tween = create_tween()
	tween.tween_property(command_menu, "modulate:a", 1.0, 0.1)
	
	print("  → Connecting signals")
	command_menu.command_selected.connect(func(cmd: String):
		print("[CommandMenu] command_selected: ", cmd)
		match cmd:
			"Attack":
				command_menu.queue_free()
				command_menu = null
				Globals.battle_manager.request_action(BattleActions.Actions.ATTACK)
			
			"Defend":
				command_menu.queue_free()
				command_menu = null
				Globals.battle_manager.request_action(BattleActions.Actions.DEFEND)
			
			"Skill":
				var current_actor = Globals.battle_manager.turn_manager.current_turn.actor
				if current_actor and current_actor.skills and current_actor.skills.size() > 0:
					command_menu.show_skills_for_actor(current_actor)
			
			"Item":
				command_menu.show_items()
			
			"Run":
				command_menu.queue_free()
				command_menu = null
				Globals.battle_manager.end_battle()
	)
	
	command_menu.skill_selected.connect(func(skill: Skill):
		command_menu.queue_free()
		command_menu = null
		Globals.battle_manager.request_action(BattleActions.Actions.SKILL, skill)
	)

	command_menu.item_selected.connect(func(item: Item):
		command_menu.queue_free()
		command_menu = null
		Globals.battle_manager.request_action(BattleActions.Actions.ITEM, item)
	)

	print("[BattleScene] _show_command_menu complete")

func _unhandled_input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		if Globals.battle_manager.state_machine.can_cancel():
			Globals.battle_manager.targeting_system.cancel()

func _on_targeting_started(target_type) -> void:
	print("[BattleScene] Targeting started with type: ", target_type)
	
	# Get all battle sprites
	for sprite in get_tree().get_nodes_in_group("battle_actor_sprites"):
		if not sprite.has_method("set_targetable"):
			continue
		
		# Get the actor from the sprite
		var actor: BattleActor = null
		
		# Try to get actor from sprite directly
		if sprite.has_method("get_battle_actor"):
			actor = sprite.get_battle_actor()
		elif sprite.get("_battle_actor"):
			actor = sprite.get("_battle_actor")
		
		# Try parent container's meta
		if not actor and sprite.get_parent() and sprite.get_parent().has_meta("battle_actor"):
			actor = sprite.get_parent().get_meta("battle_actor")
		
		if not actor:
			print("[BattleScene] Warning: Could not find actor for sprite")
			continue
		
		# Determine if this actor should be targetable
		var should_target = _should_be_targetable(actor)
		print("[BattleScene] Actor %s targetable: %s" % [actor.display_name, should_target])
		sprite.set_targetable(should_target)

func _on_targeting_canceled() -> void:
	for sprite in get_tree().get_nodes_in_group("battle_actor_sprites"):
		if sprite.has_method("set_targetable"):
			sprite.set_targetable(false)
	
	if Globals.battle_manager.state_machine.current_state == BattleStateMachine.BattleState.PLAYER_INPUT:
		var current_actor = Globals.battle_manager.turn_manager.current_turn.actor
		if current_actor is Character:
			print("[BattleScene] Re-showing menu for: ", current_actor.display_name)
			_show_command_menu(current_actor)
	else:
		print("[BattleScene] Not in PLAYER_INPUT, not showing menu")

func _should_be_targetable(actor: BattleActor) -> bool:
	if not Globals.battle_manager.targeting_system:
		return false
	
	var target_type = Globals.battle_manager.targeting_system.current_type
	
	print("[BattleScene] Checking targetability - Type: %s, Actor: %s (is_enemy: %s, alive: %s)" % [
		target_type,
		actor.display_name,
		actor.is_enemy,
		actor.is_alive()
	])
	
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

func _on_enemy_clicked(enemy: Enemy):
	if not Globals.battle_manager.targeting_system or not Globals.battle_manager.targeting_system.is_targeting:
		return
	
	Globals.battle_manager.targeting_system.handle_click(enemy)

func _on_ally_clicked(character: Character):
	if not Globals.battle_manager.targeting_system or not Globals.battle_manager.targeting_system.is_targeting:
		return
	
	Globals.battle_manager.targeting_system.handle_click(character)

func _display_victory_screen(rewards: BattleReward) -> void:
	clear_character_panels()
	
	var victory_screen = load(SceneRegistry.VICTORY_SCREEN).instantiate()
	Globals.game_manager.add_child_to_gui(victory_screen)
	
	victory_screen.show_results(rewards, Globals.battle_manager.data.characters)
	
	await victory_screen.continue_pressed
	victory_screen.queue_free()

func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout
