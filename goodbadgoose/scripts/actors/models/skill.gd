class_name Skill
extends Resource

@export var name: String = "Unnamed"
@export var effect_value: int = 10
@export var target_type: TargetingSystem.TargetTypes = TargetingSystem.TargetTypes.ENEMY
@export var resource_cost: int = 10
@export var effect_type: EffectTypes.Types = EffectTypes.Types.DAMAGE
@export var vfx: VfxResource
@export var sfx: SfxResource
