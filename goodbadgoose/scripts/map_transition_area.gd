extends Area2D

@export var target_map: String
@export var spawn_point: String = "Start"

func _ready():
	add_to_group("map_transitions")
	connect("body_entered", _on_body_entered)
	disable()  # Prevent early triggering

func _on_body_entered(body):
	if body.name == "Player":
		print("[MapTransitionArea] →", target_map, "@", spawn_point)
		call_deferred("trigger_transition")
		
func trigger_transition():
	MapManager.request_map_transition(target_map, spawn_point)

func enable():
	self.monitoring = true
	self.set_deferred("monitoring", true)  # Make sure it's active after physics update

func disable():
	self.monitoring = false
	self.set_deferred("monitoring", false)
