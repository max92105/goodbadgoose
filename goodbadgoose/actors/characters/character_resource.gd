class_name CharacterResource extends Resource

@export var character_id: String
@export var name: String
@export var profession_name: String
@export_multiline var description: String
@export var portrait: Texture2D

@export_group("Base Stats")
@export var base_hp: int = 20
@export var base_resource: int = 10
@export var base_power: int = 5
@export var base_defense: int = 3
@export var base_initiative_min: int = 5
@export var base_initiative_max: int = 20

@export_group("Visual")
@export var battle_sprite_scene: PackedScene
@export var overworld_sprite_scene: PackedScene

@export_group("Skills")
@export var starting_skills: Array[Skill] = []

@export_group("Growth")
@export var hp_per_level: float = 5.0
@export var resource_per_level: float = 2.0
@export var power_per_level: float = 1.2
@export var defense_per_level: float = 1.0
