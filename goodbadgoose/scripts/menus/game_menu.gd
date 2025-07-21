extends CanvasLayer

func _ready():
	$Control/ButtonContainer/Resume.pressed.connect(_on_resume_pressed)
	$Control/ButtonContainer/Exit.pressed.connect(_on_exit_button_pressed)
	
func _on_resume_pressed():
	visible = false
	get_tree().paused = false
	GameManager.game_state.current_mode = GameState.Mode.EXPLORATION
	
func _on_exit_button_pressed():
	get_tree().quit()
