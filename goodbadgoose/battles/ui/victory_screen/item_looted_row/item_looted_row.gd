extends Control
class_name ItemLootedRow

@onready var name_label: Label = $Panel/HBoxContainer/ItemName
@onready var quantity_label: Label = $Panel/HBoxContainer/ItemQuantity

var _item_name: String
var _quantity: int

func initialize(item_name: String, quantity: int) -> void:
	_item_name = item_name
	_quantity = quantity

func _ready():
	if _item_name != null:
		name_label.text = _item_name
		quantity_label.text = str(_quantity)
