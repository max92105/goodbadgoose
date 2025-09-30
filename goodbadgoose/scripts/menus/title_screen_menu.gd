extends VBoxContainer

func _ready():
	attach_event(true)
	
func _exit_tree():
	attach_event(false)
	
func _new_game_pressed():
	new_game()

func _continue_pressed():
	continue_game()

func _exit_pressed():
	exit_game()
	
func _sandbox_pressed():
	sandbox()
	
func attach_event(attach: bool) -> void:	
	var menuActions = {
		$NewGame: "_new_game_pressed",
		$Continue: "_continue_pressed",
		$Exit: "_exit_pressed",
		$Sandbox: "_sandbox_pressed"
	}

	for action in menuActions.keys():		
		var callback = Callable(self, menuActions[action])
		
		if attach:
			if not action.is_connected("pressed", callback):
				action.connect("pressed", callback)
		else:
			if action.is_connected("pressed", callback):
				action.disconnect("pressed", callback)
		
func new_game() -> void:
	Globals.game_manager.clear_gui_scene(true)
	Globals.game_manager.change_main_scene(SceneRegistry.MAP1)
	
func continue_game() -> void:
	push_error("Not implemented")	

func exit_game() -> void:
	get_tree().quit()
	
func sandbox() -> void:
	Globals.game_manager.clear_gui_scene(true)
	Globals.game_manager.change_main_scene(SceneRegistry.SANDBOX1)
