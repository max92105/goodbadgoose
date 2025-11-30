extends Panel

func _ready():
	if Engine.is_editor_hint():
		visible = true
	else:
		queue_free()
