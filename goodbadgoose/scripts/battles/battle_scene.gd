extends Control

const COMMAND_MENU_SCENE := preload("res://scenes/menus/CommandMenu.tscn")
const ENEMY_COLORS := [
	Color.RED, Color.GREEN, Color.BLUE,
	Color.YELLOW, Color.MAGENTA, Color.CYAN, Color.ORANGE
]

var enemy_slots: Array = []
var player_slots: Array = []

var command_menu: CommandMenu

var is_targeting := false
var param_battle_action = null
var param_battle_action_data = null
var current_target_type: TargetingSystem.TargetTypes = TargetingSystem.TargetTypes.NONE
var selected_targets: Array = []

func _ready():
	print("[BattleScene] Starting battle")
	$Camera2D.make_current()

	_show_background()
	_load_slot_layout()
	_spawn_characters()
	_spawn_enemies()

	BattleManager.register_battle_scene(self)
	
	await BattleManager.next_turn()

func _show_background():
	var bg_path = BattleManager.battle_data.get("background", "")
	if bg_path != "":
		$BattleBackground.texture = load(bg_path)

func _load_slot_layout():
	var bg_path = BattleManager.battle_data.get("background", "")
	var base_name = bg_path.get_file().get_basename()
	var layout_path = "res://scenes/battles/layouts/%sSlotLayout.tscn" % base_name

	if ResourceLoader.exists(layout_path):
		var layout_scene = load(layout_path).instantiate()
		$EnemySlotLayout.add_child(layout_scene)

		enemy_slots.clear()
		player_slots.clear()

		for slot in layout_scene.get_children():
			if slot is EnemySlot:
				enemy_slots.append(slot)
			elif slot is CharacterSlot:
				player_slots.append(slot)
	else:
		print("[BattleScene] No slot layout found for", base_name)

func _spawn_characters():
	for i in range(min(player_slots.size(), BattleManager.characters.size())):
		var actor: Character = BattleManager.characters[i]
		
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
			if is_targeting:
				if event is InputEventMouseButton and event.pressed:
					_on_ally_clicked(actor)
				elif event is InputEventMouseMotion:
					_show_glow(container)
			else:
				_hide_glow(container)
		)

		square.mouse_exited.connect(func():
			if is_targeting:
				_hide_glow(container)
		)

		container.add_child(square)
		$SpriteLayer.add_child(container)

func _spawn_enemies():
	var used_slots: Array = []
	for i in range(BattleManager.enemies.size()):
		var enemy: Enemy = BattleManager.enemies[i]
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
		if is_targeting:
			if event is InputEventMouseButton and event.pressed:
				_on_enemy_clicked(enemy)
			elif event is InputEventMouseMotion:
				_show_glow(container)
		else:
			_hide_glow(container)
	)
	square.mouse_exited.connect(func(): if is_targeting: _hide_glow(container))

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

	command_menu = COMMAND_MENU_SCENE.instantiate()
	add_child(command_menu)

	command_menu.command_selected.connect(_on_command_selected)
	command_menu.skill_selected.connect(func(skill: Skill):
		command_menu.queue_free()
		command_menu = null
		_enter_targeting_mode(skill)
	)

	var sprite = _find_sprite_for_actor(actor)
	command_menu.global_position = sprite.global_position + Vector2(-72, -10) if sprite else Vector2(200, 300)

func _on_command_selected(command: String):
	match command:
		"Attack":
			command_menu.queue_free()
			command_menu = null
			param_battle_action = BattleActions.Actions.ATTACK
			_enter_targeting_mode()

		"Defend":
			command_menu.queue_free()
			command_menu = null
			BattleManager.execute_current_turn_action([], BattleActions.Actions.DEFEND)

		"Run":
			command_menu.queue_free()
			command_menu = null
			BattleManager.end_battle()

		"Skill":
			var actor = BattleManager.get_current_turn_actor()
			if actor and actor.skills and actor.skills.size() > 0:
				command_menu.show_skills_for_actor(actor)
			else:
				print("No skills to show.")

func _enter_targeting_mode(param = null):
	var actor = BattleManager.get_current_turn_actor()

	is_targeting = true
	selected_targets.clear()

	if param is Skill:
		param_battle_action = BattleActions.Actions.SKILL
		param_battle_action_data = param
		current_target_type = param.target_type
	elif param_battle_action == BattleActions.Actions.ATTACK:
		current_target_type = TargetingSystem.TargetTypes.ENEMY
	else:
		current_target_type = TargetingSystem.TargetTypes.NONE
		return

	match current_target_type:
		TargetingSystem.TargetTypes.SELF:
			selected_targets = [actor]
			await _resolve_action()

		TargetingSystem.TargetTypes.ALL_ENEMIES:
			selected_targets = BattleManager.enemies.filter(func(e): return not e.is_dead())
			await _resolve_action()

		TargetingSystem.TargetTypes.ALL_ALLIES:
			selected_targets = BattleManager.characters.filter(func(c): return not c.is_dead())
			await _resolve_action()

		TargetingSystem.TargetTypes.ALL_FAINTED_ALLIES:
			selected_targets = BattleManager.characters.filter(func(c): return c.is_dead())
			await _resolve_action()

		TargetingSystem.TargetTypes.FAINTED_ALLY:
			print("Click on a fainted ally")  # ← we’ll handle this later with player clicking

		TargetingSystem.TargetTypes.ENEMY:
			print("Click an enemy to attack")  # ← triggers _on_enemy_clicked

		TargetingSystem.TargetTypes.ALLY:
			print("Click an ally to target")  # ← triggers _on_ally_clickedck.")
			
func _on_enemy_clicked(enemy: Enemy):
	if not is_targeting:
		return

	if current_target_type == TargetingSystem.TargetTypes.ENEMY:
		selected_targets = [enemy]
		await _resolve_action()

func _on_ally_clicked(character: Character):
	if not is_targeting:
		return

	if current_target_type in [TargetingSystem.TargetTypes.ALLY, TargetingSystem.TargetTypes.FAINTED_ALLY]:
		selected_targets = [character]
		await _resolve_action()
		
func _resolve_action():
	is_targeting = false

	await BattleManager.execute_current_turn_action(
		selected_targets,
		param_battle_action,
		param_battle_action_data
	)

	param_battle_action = null
	param_battle_action_data = null
	current_target_type = TargetingSystem.TargetTypes.NONE
	selected_targets.clear()

func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout
