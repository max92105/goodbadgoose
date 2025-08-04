class_name Item
extends Resource

@export var id: String
@export var name: String
@export var icon_file: String
@export var description: String
@export var max_stack: int = 99
@export var can_be_used_from_inventory: bool = true

func update(props: Dictionary) -> Item:
	for key in props.keys():
		if self.has_method("set") and key in self:
			self.set(key, props[key])
	return self
