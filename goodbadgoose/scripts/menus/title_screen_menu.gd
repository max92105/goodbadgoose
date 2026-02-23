extends VBoxContainer

func _ready():
	CommandDispatcher.NEW_GAME.connect(on_new_game)
	
func _exit_tree():
	CommandDispatcher.NEW_GAME.disconnect(on_new_game)
	
func on_new_game():
	Globals.game_manager.start_game()

func _continue_pressed():
	continue_game()

func _exit_pressed():
	exit_game()
	
func _sandbox_pressed():
	sandbox()
	
#func attach_event(attach: bool) -> void:	
#	var menuActions = {
#		$NewGame: "_new_game_pressed",
#		$Continue: "_continue_pressed",
#		$Exit: "_exit_pressed",
#		$Sandbox: "_sandbox_pressed"
#	}
#
#	for action in menuActions.keys():		
#		var callback = Callable(self, menuActions[action])
#		
#		if attach:
#			if not action.is_connected("pressed", callback):
#				action.connect("pressed", callback)
#		else:
#			if action.is_connected("pressed", callback):
#				action.disconnect("pressed", callback)
		
	
func continue_game() -> void:
	push_error("Not implemented")	

func exit_game() -> void:
	get_tree().quit()
	
func sandbox() -> void:
	Globals.game_manager.change_main_scene(SceneRegistry.SANDBOX1)
