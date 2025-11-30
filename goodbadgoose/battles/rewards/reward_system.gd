class_name RewardSystem

static func generate_rewards(enemies: Array) -> BattleReward:
	var battle_reward = BattleReward.new()

	battle_reward.loot.append(InventoryItem.new().update({
		item = Globals.inventory_manager._create_item_by_id("potion"),
		quantity = 2
	}))
	battle_reward.loot.append(InventoryItem.new().update({
		item =  Globals.inventory_manager._create_item_by_id("bomb"),
		quantity = 1
	}))
	battle_reward.loot.append(InventoryItem.new().update({
		item =  Globals.inventory_manager._create_item_by_id("reviveallfeather"),
		quantity = 1
	}))
	battle_reward.loot.append(InventoryItem.new().update({
		item =  Globals.inventory_manager._create_item_by_id("revivefeather"),
		quantity = 1
	}))

	return battle_reward

static func apply_rewards(battle_reward : BattleReward, characters: Array,):
	var exp_per_character = battle_reward.experience / characters.size()

	for character in characters:
		character.gain_exp(exp_per_character)

	for item in battle_reward.loot:
		Globals.inventory_manager.add(item.item, item.quantity)
		
static func get_experience_to_next_level(level : int):
	return int(100 * pow(1.5, level - 1))
