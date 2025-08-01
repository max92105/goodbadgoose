extends Node

var floating_text_scene := preload("res://scenes/battles/VFX/FloatingText.tscn")

func show_floating_text(parent: Node, text: String, color: Color, offset := Vector2(0, -10)):
	var floating_text = floating_text_scene.instantiate()
	floating_text.text = text
	floating_text.position = offset
	
	# Apply color explicitly to the font, but preserve modulate for fade-out
	var ls := LabelSettings.new()
	ls.font_color = color
	floating_text.label_settings = ls
	
	# Optional: if you want the text to fade via alpha
	floating_text.modulate = Color(1, 1, 1, color.a)
	
	#Assure to be on top
	floating_text.z_index = 100
	
	parent.add_child(floating_text)
	
func fade_out_node(node: Node, duration: float = 0.5):
	var tween := node.create_tween()
	tween.tween_property(node, "modulate:a", 0.0, duration)
	tween.tween_callback(node.queue_free)
