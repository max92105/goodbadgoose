class_name Equipment
extends Item

@export var allowed_classes: Array[String] = []

func _init():
	can_be_used_from_inventory = false
