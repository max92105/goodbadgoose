class_name EnemyDatabase
extends Node

# Central enemy definitions — by ID or name
const ENEMIES := {
	"slime": {
		name = "Slime",
		size = Slot.Size.SMALL,
		max_hp = 20,
		initiative = 10,
		battle_sprite_scene = 'res://scenes/actors/SlimeSprite.tscn'
	},
	"bat": {
		name = "Bat",
		size = Slot.Size.SMALL,
		max_hp = 10,
		initiative = 18,
		battle_sprite_scene = 'res://scenes/actors/BatSprite.tscn'
	},
	"ogre": {
		name = "Ogre",
		size = Slot.Size.MEDIUM,
		max_hp = 80,
		initiative = 6,
		battle_sprite_scene = 'res://scenes/actors/OgreSprite.tscn'
	}
}

# Returns a fresh instance of an enemy from ID
static func create_enemy(id: String) -> Enemy:
	if not ENEMIES.has(id):
		push_error("Enemy ID '%s' not found in EnemyDatabase." % id)
		return Enemy.new()

	var data = ENEMIES[id]
	var enemy = Enemy.new()
	for key in data:
		enemy.set(key, data[key])

	# Ensure full HP
	enemy.current_hp = enemy.max_hp
	return enemy
