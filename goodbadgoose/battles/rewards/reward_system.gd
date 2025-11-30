class_name RewardSystem

static func generate_rewards(enemies: Array) -> BattleReward:
	var battle_reward = BattleReward.new()
	
	# Calculate total experience and gold from all enemies
	var total_experience = 0
	var total_gold = 0
	
	for enemy in enemies:
		total_experience += enemy.xp_reward
		total_gold += randi_range(enemy.gold_min, enemy.gold_max)
		
		# Roll for loot drops from enemy's loot table
		if enemy.loot_table != null:
			var dropped_items = _roll_loot_table(enemy.loot_table)
			if dropped_items != null:
				battle_reward.loot.append(dropped_items)
	
	battle_reward.experience = total_experience
	battle_reward.gold = total_gold
	
	return battle_reward

static func _roll_loot_table(loot_table) -> InventoryItem:
	var dropped_items = null
	
	if loot_table.items.size() > 0:
		var random_item = loot_table.items[randi() % loot_table.items.size()]
		
		# Roll for drop chance (you can add drop_chance to loot table or item)
		var drop_chance = 0.8 # Default 30% chance, adjust as needed
		
		#if loot_table.has("drop_chance"):
			#drop_chance = loot_table.drop_chance
		
		var roll = randf()
		if roll <= drop_chance:
			var quantity = 1
			
			#if loot_table.has("quantity_min") and loot_table.has("quantity_max"):
				#quantity = randi_range(loot_table.quantity_min, loot_table.quantity_max)
			dropped_items = InventoryItem.new()
			dropped_items.item = random_item
			dropped_items.quantity = quantity
	
	return dropped_items

static func apply_rewards(battle_reward: BattleReward, characters: Array):
	var exp_per_character = battle_reward.experience / characters.size()

	for character in characters:
		character.gain_exp(exp_per_character)
	
	# Add gold to inventory (assuming gold is handled separately or as special item)
	# You may need to create a Gold item resource or handle this differently
	if battle_reward.gold > 0:
		# TODO: Handle gold - either create a Gold item or add to player stats
		pass

	# Add loot items to inventory using the new add() method
	for item_data in battle_reward.loot:
		Globals.inventory_manager.add(item_data.item, item_data.quantity)
		
static func get_experience_to_next_level(level: int):
	return int(100 * pow(1.5, level - 1))
