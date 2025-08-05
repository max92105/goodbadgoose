extends Control

const ENEMY_COLORS := [
	Color.RED, Color.GREEN, Color.BLUE,
	Color.YELLOW, Color.MAGENTA, Color.CYAN, Color.ORANGE
]

@onready var character_panel_container = $CanvasLayer/CharacterPanelContainer
@onready var character_panel_scene: PackedScene = preload("res://scenes/battles/CharacterPanel.tscn")


var enemy_slots: Array = []
var player_slots: Array = []

var command_menu: CommandMenu

func _ready():
	print("[BattleScene] Starting battle")
	
	$Camera2D.make_current()
	
	BattleManager.register_battle_scene(self)
	
	set_process_unhandled_input(true)

	_show_background()
	_load_slot_layout()
	_spawn_characters()
	_spawn_enemies()

func _show_background():
	var bg_path = BattleManager.data.background_path
	if bg_path != "":
		$BattleBackground.texture = load(bg_path)

func _load_slot_layout():
	var layout_path =  BattleManager.data.slot_layout_path

	if ResourceLoader.exists(layout_path):
		var layout_scene = load(layout_path).instantiate()
		$SpriteLayer.add_child(layout_scene)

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
	for i in range(min(player_slots.size(), BattleManager.data.characters.size())):
		var actor: Character = BattleManager.data.characters[i]
		
		var container := Node2D.new()
		container.position = player_slots[i].global_position
		container.set_meta("battle_actor", actor)

		var square := ColorRect.new()
		square.color = Color(1, 0.3, 0.3)
		square.size = Vector2(32, 32)
		square.position = Vector2.ZERO
		square.mouse_filter = Control.MOUSE_FILTER_PASS

		var glow := ColorRect.new()
		glow.size = square.size + Vector2(8, 8)
		glow.position = Vector2(-4, -4)
		glow.color = Color(1, 1, 0, 0.4)
		glow.visible = false
		glow.name = "Glow"
		container.add_child(glow)
		container.move_child(glow, 0)

		square.gui_input.connect(func(event):
			if BattleManager.targeting_system.is_targeting:
				if event is InputEventMouseButton and event.pressed:
					_on_ally_clicked(actor)
				elif event is InputEventMouseMotion:
					_show_glow(container)
			else:
				_hide_glow(container)
		)

		square.mouse_exited.connect(func():
			if BattleManager.targeting_system.is_targeting:
				_hide_glow(container)
		)

		container.add_child(square)
		$SpriteLayer.add_child(container)

func update_character_panels(characters: Array):
	print(">>> START update_character_panels")

	var existing_panels := {}
	# Index existing panels by character name
	for panel in character_panel_container.get_children():
		if panel is CharacterPanel:
			existing_panels[panel.character_name] = panel

	# Track which characters were updated (for cleanup)
	var seen_characters := []

	for character in characters:
		var panel: CharacterPanel = existing_panels.get(character.name)

		if panel == null:
			print("   + Creating new panel for:", character.name)
			panel = character_panel_scene.instantiate() as CharacterPanel
			if panel == null:
				push_error("Failed to cast to CharacterPanel!")
				continue
			character_panel_container.add_child(panel)
		else:
			print("   ~ Updating existing panel for:", character.name)

		panel.character_name = character.name
		panel.current_hp = character.current_hp
		panel.max_hp = character.max_hp
		panel.current_resource = character.current_resource
		panel.max_resource = character.max_resource
		panel.portrait_texture = load("res://PlayerTest.png")
		panel.update_panel()

		seen_characters.append(character.name)

	# Remove panels for characters no longer in battle
	for panel in character_panel_container.get_children():
		if panel is CharacterPanel and not seen_characters.has(panel.character_name):
			print("   - Removing panel for:", panel.character_name)
			panel.queue_free()

	print("<<< END update_character_panels")

func _spawn_enemies():
	var used_slots: Array = []
	for i in range(BattleManager.data.enemies.size()):
		var enemy: Enemy = BattleManager.data.enemies[i]
		var slot = _find_compatible_slot(enemy, used_slots)
		if not slot:
			print("No available slot for enemy", enemy.name)
			continue

		var container := _create_enemy_sprite(enemy, slot, ENEMY_COLORS[i % ENEMY_COLORS.size()])
		$SpriteLayer.add_child(container)
		used_slots.append(slot)

func _find_compatible_slot(enemy: Enemy, used_slots: Array) -> Node2D:
	for enemy_slot in enemy_slots:
		if enemy_slot.size == enemy.size and not used_slots.has(enemy_slot):
			return enemy_slot
	return null

func _create_enemy_sprite(enemy: Enemy, slot: Node2D, color: Color) -> Node2D:
	var container := Node2D.new()
	container.position = slot.global_position
	container.set_meta("battle_actor", enemy)

	var square := ColorRect.new()
	square.color = color
	square.size = Vector2(32 * enemy.size, 32 * enemy.size)
	square.position = Vector2.ZERO
	square.mouse_filter = Control.MOUSE_FILTER_PASS

	var name_label := Label.new()
	name_label.text = enemy.name
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_label.size = square.size
	square.add_child(name_label)

	var glow := ColorRect.new()
	glow.size = square.size + Vector2(8, 8)
	glow.position = Vector2(-4, -4)
	glow.color = Color(1, 1, 0, 0.4)
	glow.visible = false
	glow.name = "Glow"
	container.add_child(glow)
	container.move_child(glow, 0)

	square.gui_input.connect(func(event):
		if BattleManager.targeting_system.is_targeting:
			if event is InputEventMouseButton and event.pressed:
				_on_enemy_clicked(enemy)
			elif event is InputEventMouseMotion:
				_show_glow(container)
		else:
			_hide_glow(container)
	)
	square.mouse_exited.connect(func(): if BattleManager.targeting_system.is_targeting: _hide_glow(container))

	container.add_child(square)
	return container

func _show_glow(node): node.get_node("Glow").visible = true
func _hide_glow(node): node.get_node("Glow").visible = false

func _find_sprite_for_actor(actor: BattleActor) -> Node:
	for node in $SpriteLayer.get_children():
		if node.has_meta("battle_actor") and node.get_meta("battle_actor") == actor:
			return node
	return null

func _show_command_menu(actor: Character):
	if command_menu:
		command_menu.queue_free()

	command_menu = SceneRegistry.COMMAND_MENU_SCENE.instantiate()
	add_child(command_menu)

	command_menu.command_selected.connect(_on_command_selected)
	
	command_menu.skill_selected.connect(func(skill: Skill):
		command_menu.queue_free()
		command_menu = null
		BattleManager.start_targeting(BattleActions.Actions.SKILL, skill)
	)

	command_menu.item_selected.connect(func(item: Item):
		command_menu.queue_free()
		command_menu = null
		BattleManager.start_targeting(BattleActions.Actions.ITEM, item)
	)

	var sprite = _find_sprite_for_actor(actor)
	command_menu.global_position = sprite.global_position + Vector2(-72, -10) if sprite else Vector2(200, 300)

func _on_command_selected(command: String):
	match command:
		"Attack":
			command_menu.queue_free()
			command_menu = null
			BattleManager.start_targeting(BattleActions.Actions.ATTACK)

		"Defend":
			command_menu.queue_free()
			command_menu = null
			BattleManager.execute_current_turn_action([], BattleActions.Actions.DEFEND)

		"Skill":
			var actor = BattleManager.get_current_turn_actor()
			if actor and actor.skills and actor.skills.size() > 0:
				command_menu.show_skills_for_actor(actor)
			else:
				print("No skills to show.")

		"Item":
			command_menu.show_items()
			
		"Run":
			command_menu.queue_free()
			command_menu = null
			BattleManager.end_battle()

func _unhandled_input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		if BattleManager.targeting_system.is_targeting:
			BattleManager.cancel_targeting()

func _on_enemy_clicked(enemy: Enemy):
	BattleManager.targeting_system.handle_click(enemy)

func _on_ally_clicked(character: Character):
	BattleManager.targeting_system.handle_click(character)

func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout
