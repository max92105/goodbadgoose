extends CanvasLayer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	$Control/ButtonContainer/Resume.pressed.connect(_on_resume_pressed)
	$Control/ButtonContainer/Exit.pressed.connect(_on_exit_button_pressed)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_on_resume_pressed()

func _on_resume_pressed() -> void:
	Globals.game_manager.close_game_menu()

func _on_exit_button_pressed() -> void:
	get_tree().quit()
