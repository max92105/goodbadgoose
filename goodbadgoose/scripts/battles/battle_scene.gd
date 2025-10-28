extends Control

@onready var character_hud_container = $CharacterHUDContainer
@onready var sprite_layer: Node2D = $SpriteLayer

var enemy_slots: Array = []
var player_slots: Array = []

var command_menu: CommandMenu

func _ready():
	print("[BattleScene] Starting battle")
	
	print("🧾 FINAL TREE STATE:")
	print_tree_pretty()
	
	$Camera2D.make_current()
	
	await Globals.battle_manager.register_battle_scene(self)

	Globals.battle_manager.targeting_system.targeting_started.connect(func(_type):
		_enter_targeting_ui()
	)
	Globals.battle_manager.targeting_system.targeting_canceled.connect(func():
		_exit_targeting_ui()
	)
	
	Globals.battle_manager.start()
	
	set_process_unhandled_input(true)

	_show_background()
	_load_slot_layout()
	_spawn_characters()
	_spawn_enemies()

func _show_background():
	var bg_path = Globals.battle_manager.data.background_path
	if bg_path != "":
		$BattleBackground.texture = load(bg_path)

func _load_slot_layout():
	var layout_path =  Globals.battle_manager.data.slot_layout_path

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

		# Instantiate the character's sprite scene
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
	# Index existing panels by character name
	for panel in character_hud_container.get_children():
		if panel is CharacterHUD:
			existing_panels[panel.character_name] = panel

	# Track which characters were updated (for cleanup)
	var seen_characters := []

	for character in characters:
		var panel: CharacterHUD = existing_panels.get(character.name)

		if panel == null:
			panel = load(SceneRegistry.CHARACTER_HUD_SCENE).instantiate() as CharacterHUD
			if panel == null:
				push_error("Failed to cast to CharacterHUD!")
				continue
			character_hud_container.add_child(panel)
		else:
			print("   ~ Updating existing panel for:", character.name)

		panel.character_name = character.name
		panel.current_hp = character.current_hp
		panel.max_hp = character.max_hp
		panel.current_resource = character.current_resource
		panel.max_resource = character.max_resource
		panel.update_panel()

		seen_characters.append(character.name)

	# Remove panels for characters no longer in battle
	for panel in character_hud_container.get_children():
		if panel is CharacterHUD and not seen_characters.has(panel.character_name):
			panel.queue_free()

func clear_character_panels():
	for panel in character_hud_container.get_children():
		if panel is CharacterHUD:
			character_hud_container.remove_child(panel)
			panel.free()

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

# In BattleScene.gd
func _find_sprite_for_actor(actor: BattleActor) -> BattleActorSprite:
	for node in sprite_layer.get_children():
		# Prefer the type check if your script has `class_name BattleActorSprite`
		if node is BattleActorSprite and node.get(" _battle_actor") == actor:
			return node

		# Fallback to meta if you still use it
		if node.has_meta("battle_actor") and node.get_meta("battle_actor") == actor:
			# If the meta is on a wrapper, try to find the scripted child
			if node is BattleActorSprite:
				return node
			for child in node.get_children():
				if child is BattleActorSprite:
					return child
			return node as BattleActorSprite  # may be null if not scripted
	return null

func _show_command_menu(actor: Character):
	if command_menu:
		command_menu.queue_free()

	command_menu = load(SceneRegistry.COMMAND_MENU_SCENE).instantiate()
	add_child(command_menu)

	command_menu.command_selected.connect(_on_command_selected)
	
	command_menu.skill_selected.connect(func(skill: Skill):
		command_menu.queue_free()
		command_menu = null
		Globals.battle_manager.start_targeting(BattleActions.Actions.SKILL, skill)
	)

	command_menu.item_selected.connect(func(item: Item):
		command_menu.queue_free()
		command_menu = null
		Globals.battle_manager.start_targeting(BattleActions.Actions.ITEM, item)
	)

	var sprite = _find_sprite_for_actor(actor)
	command_menu.global_position = sprite.global_position + Vector2(-72, -10) if sprite else Vector2(200, 300)

func _on_command_selected(command: String):
	match command:
		"Attack":
			command_menu.queue_free()
			command_menu = null
			Globals.battle_manager.start_targeting(BattleActions.Actions.ATTACK)

		"Defend":
			command_menu.queue_free()
			command_menu = null
			Globals.battle_manager.execute_current_turn_action([], BattleActions.Actions.DEFEND)

		"Skill":
			var actor = Globals.battle_manager.get_current_turn_actor()
			if actor and actor.skills and actor.skills.size() > 0:
				command_menu.show_skills_for_actor(actor)
			else:
				print("No skills to show.")

		"Item":
			command_menu.show_items()
			
		"Run":
			command_menu.queue_free()
			command_menu = null
			Globals.battle_manager.end_battle()

func _unhandled_input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		if Globals.battle_manager.targeting_system.is_targeting:
			Globals.battle_manager.cancel_targeting()
			
func _enter_targeting_ui():
	for enemy_sprite in get_tree().get_nodes_in_group("battle_actor_sprites"):
		enemy_sprite.set_targetable(true)

func _exit_targeting_ui():
	for enemy_sprite in get_tree().get_nodes_in_group("battle_actor_sprites"):
		enemy_sprite.set_targetable(false)

func _on_enemy_clicked(enemy: Enemy):
	if not Globals.battle_manager.targeting_system or not Globals.battle_manager.targeting_system.is_targeting:
		return
	
	Globals.battle_manager.targeting_system.handle_click(enemy)

func _on_ally_clicked(character: Character):
	if not Globals.battle_manager.targeting_system or not Globals.battle_manager.targeting_system.is_targeting:
		return
	
	Globals.battle_manager.targeting_system.handle_click(character)

func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout
