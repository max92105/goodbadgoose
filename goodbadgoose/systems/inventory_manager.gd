class_name InventoryManager extends Node

var inventory: Array = []

func _ready():
	_initialize_default_items()

func get_items() -> Array:
	return inventory.duplicate()

func _create_item_by_id(id: String) -> Item:
	match id:
		"potion":
			return Consumable.new().update({
				id = "potion",
				name = "Potion",
				icon_file = "Consumable.png",
				description = "Restores a small amount of HP.",
				effect_value = 15,
				effect_type = EffectTypes.Types.HEAL,
				target_type = TargetingSystem.TargetTypes.ALLY
			})
		"hipotion":
			return Consumable.new().update({
				id = "hipotion",
				name = "Hi-Potion",
				icon_file = "Consumable.png",
				description = "Restores a medium amount of HP.",
				effect_value = 50,
				effect_type = EffectTypes.Types.HEAL,
				target_type = TargetingSystem.TargetTypes.ALLY
			})
		"elixir":
			return Consumable.new().update({
				id = "elixir",
				name = "Elixir",
				icon_file = "Consumable.png",
				description = "Fully restores HP and MP.",
				effect_value = 100,
				effect_type = EffectTypes.Types.HEAL,
				target_type = TargetingSystem.TargetTypes.ALLY
			})
		"antidote":
			return Consumable.new().update({
				id = "antidote",
				name = "Antidote",
				icon_file = "Consumable.png",
				description = "Cures poison.",
				effect_value = 15,
				effect_type = EffectTypes.Types.HEAL,
				target_type = TargetingSystem.TargetTypes.SELF
			})
		"bomb":
			return Consumable.new().update({
				id = "bomb",
				name = "Bomb",
				icon_file = "Consumable.png",
				description = "Damage an enemy.",
				effect_value = 15,
				effect_type = EffectTypes.Types.DAMAGE,
				target_type = TargetingSystem.TargetTypes.ENEMY,
				can_be_used_from_inventory = false
			})
		"bomball":
			return Consumable.new().update({
				id = "bomball",
				name = "Bomb All",
				icon_file = "Consumable.png",
				description = "Damage all enemies.",
				effect_value = 30,
				effect_type = EffectTypes.Types.DAMAGE,
				target_type = TargetingSystem.TargetTypes.ALL_ENEMIES,
				can_be_used_from_inventory = false
			})
		"revivefeather":
			return Consumable.new().update({
				id = "revivefeather",
				name = "Revive Feather",
				icon_file = "Consumable.png",
				description = "Revives a fallen ally.",
				effect_value = 15,
				effect_type = EffectTypes.Types.HEAL,
				target_type = TargetingSystem.TargetTypes.FAINTED_ALLY
			})
		"reviveallfeather":
			return Consumable.new().update({
				id = "reviveallfeather",
				name = "Revive All Feather",
				icon_file = "Consumable.png",
				description = "Revives all fallen allies.",
				effect_value = 15,
				effect_type = EffectTypes.Types.HEAL,
				target_type = TargetingSystem.TargetTypes.ALL_FAINTED_ALLIES
			})
		"BronzeSword":
			return Weapon.new().update({
				id = "BronzeSword",
				name = "Bronze Sword",
				icon_file = "Weapon.png",
				attack_bonus = 5,
				allowed_classes = ["Warrior", "Knight", "Thief"],
				description = "Sword made of bronze"
			})
		"IronSword":
			return Weapon.new().update({
				id = "IronSword",
				name = "Iron Sword",
				icon_file = "Weapon.png",
				attack_bonus = 8,
				allowed_classes = ["Warrior", "Knight"],
				description = "Sword made of iron"
			})
		"MagicStaff":
			return Weapon.new().update({
				id = "MagicStaff",
				name = "Magic Staff",
				icon_file = "Weapon.png",
				attack_bonus = 6,
				allowed_classes = ["Mage", "Healer"]
			})
		"LeatherArmor":
			return Armor.new().update({
				id = "LeatherArmor",
				name = "Leather Armor",
				icon_file = "Armor.png",
				defense_bonus = 3,
				allowed_classes = ["Warrior", "Knight", "Thief", "Ranger"]
			})
		"ChainMail":
			return Armor.new().update({
				id = "ChainMail",
				name = "Chain Mail",
				icon_file = "Armor.png",
				defense_bonus = 6,
				allowed_classes = ["Warrior", "Knight"]
			})
		"WizardRobe":
			return Armor.new().update({
				id = "WizardRobe",
				name = "Wizard Robe",
				icon_file = "Armor.png",
				defense_bonus = 4,
				allowed_classes = ["Mage", "Healer"]
			})
		_:
			return null

func _initialize_default_items():
	inventory.clear()
	add(_create_item_by_id("potion"), 5)
	add(_create_item_by_id("hipotion"), 2)
	add(_create_item_by_id("elixir"), 1)
	add(_create_item_by_id("antidote"), 7)
	add(_create_item_by_id("bomb"), 3)
	add(_create_item_by_id("bomball"), 3)
	add(_create_item_by_id("revivefeather"), 3)
	add(_create_item_by_id("BronzeSword"), 2)
	add(_create_item_by_id("IronSword"), 1)
	add(_create_item_by_id("MagicStaff"), 3)
	add(_create_item_by_id("LeatherArmor"), 2)
	add(_create_item_by_id("ChainMail"), 3)
	add(_create_item_by_id("WizardRobe"), 1)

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
