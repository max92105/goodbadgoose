extends Node2D
#
#var enemy: Enemy = null
#
#var sprite: Sprite2D
#var glow: ColorRect
#var area: Area2D
#
#func set_enemy(e: Enemy):
	#enemy = e
#
#func _ready():
	#sprite = get_node("Sprite2D")
	#glow = get_node("Glow")
	#area = get_node("Area2D")
#
	#print("✅ EnemySprite _ready() running")
#
	#if not area:
		#print("❌ Area2D node not found!")
	#else:
		#print("✅ Area2D found, connecting signals...")
		#area.input_event.connect(_on_input_event)
		#area.mouse_entered.connect(_on_mouse_entered)
		#area.mouse_exited.connect(_on_mouse_exited)
#
	#if not glow:
		#print("❌ Glow node not found!")
	#else:
		#print("✅ Glow node found")
#
#func _on_input_event(viewport, event, shape_idx):
	#if event is InputEventMouseButton and event.pressed:
		#print("🟢 Enemy clicked:", enemy.name)
#
#func _on_mouse_entered():
	#if BattleManager.targeting_system.is_targeting:
		#show_glow()
#
#func _on_mouse_exited():
	#if BattleManager.targeting_system.is_targeting:
		#hide_glow()
#
#func show_glow():
	#if glow:
		#glow.visible = true
#
#func hide_glow():
	#if glow:
		#glow.visible = false
