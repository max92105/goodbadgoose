class_name VfxResource
extends Resource

# optional pieces — use what you need
@export var cast_scene: PackedScene       # optional: plays on caster first
@export var projectile_scene: PackedScene # optional: travels from caster to target
@export var impact_scene: PackedScene     # plays on each target on hit
@export var speed_px_s: float = 900.0
@export var caster_offset := Vector2(0, -8)
@export var target_offset := Vector2(0, -8)
