extends Area2D

@export var target_map_path: String
@export var spawn_point: String

func _ready():
	add_to_group("map_transitions")
	connect("body_entered", _on_body_entered)
	# Prevent early trigger while transitioning
	disable()  

func _on_body_entered(body):
	if body is Player:
		call_deferred("trigger_transition")
		
func trigger_transition():
	Globals.exploration_manager.enter_new_map(target_map_path, spawn_point)

func enable():
	self.monitoring = true
	self.set_deferred("monitoring", true)

func disable():
	self.monitoring = false
	self.set_deferred("monitoring", false)
