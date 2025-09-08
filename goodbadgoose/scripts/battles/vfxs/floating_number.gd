extends Label

@export var move_up_distance := 40
@export var duration := 1.0

func _ready():
	# Optional: set alpha to 1 since we're already tweening alpha in modulate
	modulate = Color(1, 1, 1, 1)

	# Use the modulate color (set externally) for the font too
	add_theme_color_override("font_color", modulate)

	var tween = create_tween()
	tween.tween_property(self, "position", position - Vector2(0, move_up_distance), duration)
	tween.tween_property(self, "modulate:a", 0.0, duration).set_trans(Tween.TRANS_LINEAR)
	tween.tween_callback(self.queue_free)
