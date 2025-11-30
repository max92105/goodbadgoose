class_name InventoryManager extends Node

var inventory: Array = []

func _ready():
	_initialize_default_items()

func get_items() -> Array:
	return inventory.duplicate()

func _initialize_default_items():
	inventory.clear()

func add(item: Item, amount := 1):
	if item == null or amount <= 0:
		return

	for entry in inventory:
		if entry.item.id == item.id:
			if entry.is_stackable():
				entry.quantity += amount
				return
			else:
				break

	if item.max_stack > 1:
		inventory.append(InventoryItem.new().update({item = item, quantity = amount}))
	else:
		for i in range(amount):
			inventory.append(InventoryItem.new().update({item = item, quantity = 1}))

func remove(item: Item, quantity := 1) -> bool:
	var item_id = item.id
	for entry in inventory:
		if entry.item.id == item_id:
			if entry.quantity < quantity:
				return false
			entry.quantity -= quantity
			if entry.quantity <= 0:
				inventory.erase(entry)
			return true
	return false

func has_item(item_id: String) -> bool:
	for entry in inventory:
		if entry.item.id == item_id and entry.quantity > 0:
			return true
	return false

func get_quantity(item_id: String) -> int:
	for entry in inventory:
		if entry.item.id == item_id:
			return entry.quantity
	return 0
