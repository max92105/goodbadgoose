extends Control

var slot_nodes: Array = []

func _ready():
	print("[BattleScene] Starting professional battle")
	$Camera2D.make_current()

	_show_background()
	_load_slot_layout()
	_spawn_players()
	_spawn_enemies()

	$CanvasLayer/EndBatttleButton.pressed.connect(_on_end_battle)

func _show_background():
	var bg_path = BattleManager.battle_data.get("background", "")
	if bg_path != "":
		$BattleBackground.texture = load(bg_path)

func _load_slot_layout():
	var bg_path = BattleManager.battle_data.get("background", "")
	var base_name = bg_path.get_file().get_basename()  # e.g., "Forest"
	var layout_path = "res://scenes/battles/layouts/%sSlotLayout.tscn" % base_name

	if ResourceLoader.exists(layout_path):
		var layout_scene = load(layout_path).instantiate()
		$EnemySlotLayout.add_child(layout_scene)

		# Collect slot nodes
		slot_nodes.clear()
		for slot in layout_scene.get_children():
			if slot is Node2D:
				slot_nodes.append(slot)
	else:
		print("[BattleScene] No slot layout found for", base_name)
		
func _spawn_enemies():
	var enemies = BattleManager.battle_data.get("enemies", [])
	var used_slots: Array = []
	
		# Define a color palette (repeatable)
	var debug_colors = [
		Color(1, 0.2, 0.2), # red
		Color(0.2, 1, 0.2), # green
		Color(0.2, 0.4, 1), # blue
		Color(1, 1, 0.2),   # yellow
		Color(1, 0.5, 1),   # pink
		Color(0.2, 1, 1),   # cyan
		Color(1, 0.6, 0.2), # orange
	]

	for i in range(enemies.size()):
		var enemy_data = enemies[i]
		var slot: Node2D = null

		for s in slot_nodes:
			if s.get("size") == size_to_string(enemy_data.size) and not used_slots.has(s):
				slot = s
				break

		if slot:
			var square = ColorRect.new()
			square.color = debug_colors[i % debug_colors.size()]
			square.size = Vector2(32 * enemy_data.size, 32 * enemy_data.size)
			square.position = slot.global_position
			
			# Add a label with the enemy's name
			var name_label = Label.new()
			name_label.text = enemy_data.name
			name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			name_label.size = square.size
			name_label.autowrap_mode = TextServer.AUTOWRAP_WORD
			name_label.clip_text = true
			name_label.label_settings = LabelSettings.new()
			name_label.label_settings.font_size = 12
			name_label.label_settings.font_color = Color.BLACK

			square.add_child(name_label)
			
			$SpriteLayer.add_child(square)

			used_slots.append(slot)
		else:
			print("[BattleScene] No slot found for enemy:", enemy_data.name)

func size_to_string(size):
	if size == 1:
		return "small"
	elif size == 2:
		return "medium"
	elif size >= 3:
		return "large"
	return "small"
	
func _spawn_players():
	for i in range(4):
		var square = ColorRect.new()
		square.color = Color(1, 0.3, 0.3)
		square.size = Vector2(32, 32)
		square.position = Vector2(900, 300 + i * 50)
		$SpriteLayer.add_child(square)
		
func _on_end_battle():
	BattleManager.end_battle()
