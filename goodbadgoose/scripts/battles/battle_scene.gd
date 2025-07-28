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

var targeting_mode := ""
var targeting_param = null

func _ready():
	print("[BattleScene] Starting battle")
	$Camera2D.make_current()

	_show_background()
	_load_slot_layout()
	_spawn_players()
	_spawn_enemies()

	BattleManager.register_battle_scene(self)
	await BattleManager.next_turn()

	$CanvasLayer/EndBatttleButton.pressed.connect(_on_end_battle)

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
			elif slot is PlayerSlot:
				player_slots.append(slot)
	else:
		print("[BattleScene] No slot layout found for", base_name)

func _spawn_players():
	for i in range(min(player_slots.size(), BattleManager.players.size())):
		var actor: Character = BattleManager.players[i]
		var square := ColorRect.new()
		square.color = Color(1, 0.3, 0.3)
		square.size = Vector2(32, 32)
		square.position = player_slots[i].global_position
		square.set_meta("battle_actor", actor)
		$SpriteLayer.add_child(square)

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
	command_menu.command_selected.connect(_on_command_selected)
	add_child(command_menu)

	var sprite = _find_sprite_for_actor(actor)
	command_menu.global_position = sprite.global_position + Vector2(-72, -10) if sprite else Vector2(200, 300)

func _on_command_selected(command: String):
	command_menu.queue_free()
	command_menu = null

	match command:
		"Attack": _enter_targeting_mode("attack")
		"Skill":
			_show_skill_menu(BattleManager.get_current_turn_actor() as Character)
		"Defend", "Run": BattleManager.next_turn()

func _show_skill_menu(character: Character):
	var popup := PopupMenu.new()
	for i in character.skills.size():
		var skill = character.skills[i]
		popup.add_item(skill.name, i)

	popup.id_pressed.connect(func(index):
		var skill = character.skills[index]
		_enter_targeting_mode("skill", skill)
	)

	add_child(popup)
	popup.position = get_global_mouse_position()  # or any custom position
	popup.popup()  # ✅ this shows the menu

func _enter_targeting_mode(mode: String, param = null):
	is_targeting = true

	print("Choose target...")

	# Highlight all valid enemies or allies
	match mode:
		"attack":
			pass  # default logic
		"skill":
			match param.target_type:
				"Enemy", "AllEnemies":
					pass  # allow clicking enemies
				"Ally", "AllAllies", "Self":
					# show a different targeting UI if you wish
					pass
					
func _on_enemy_clicked(enemy: Enemy):
	is_targeting = false

	if targeting_mode == "attack":
		await BattleManager.player_attack_target(BattleManager.get_current_turn_actor() as Character, enemy)

	elif targeting_mode == "skill":
		var user = BattleManager.get_current_turn_actor() as Character
		var skill = targeting_param

		await BattleManager.player_use_skill(user, skill, [enemy])

func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout

func _on_end_battle():
	BattleManager.end_battle()
