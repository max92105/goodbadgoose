class_name InventoryItem
extends Resource

@export var item: Item
@export var quantity: int = 1
var equipped_to: Array = []

func is_stackable() -> bool:
	return item.max_stack > 1

func available_stock() -> int:
	return quantity - equipped_to.size()

func update(props: Dictionary) -> InventoryItem:
	for key in props.keys():
		if self.has_method("set") and key in self:
			self.set(key, props[key])
	return self
