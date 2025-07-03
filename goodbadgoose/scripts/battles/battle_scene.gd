extends Control

func _ready():
	print("[BattleScene] Starting placeholder battle")

	# Example: show the correct background
	var bg_path = BattleManager.battle_data.get("background", "")
	if bg_path != "":
		$BattleBackground.texture = load(bg_path)

	# Placeholder player positions
	for i in range(4):
		var square = ColorRect.new()
		square.color = Color(1, 0.3, 0.3)
		square.size = Vector2(32, 32)
		square.position = Vector2(900, 300 + i * 50)
		$SpriteLayer.add_child(square)

	# Placeholder enemies
	var enemies = BattleManager.battle_data.get("enemies", [])
	for i in enemies.size():
		var e = enemies[i]
		var square = ColorRect.new()
		square.color = Color(0.4, 0.4, 1.0)
		square.size = Vector2(32 * e.size, 32 * e.size)
		square.position = Vector2(100 + i * 80, 200 - (e.size - 1) * 16)
		$SpriteLayer.add_child(square)

	$CanvasLayer/EndBatttleButton.pressed.connect(_on_end_battle)

func _on_end_battle():
	BattleManager.end_battle()
