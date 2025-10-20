extends Node2D

@export var texture: Texture2D
@export var hframes: int = 8
@export var vframes: int = 1
@export var fps: float = 18.0
@export var scale_pulse: float = 1.12
@export var start_alpha: float = 0.0
@export var mid_alpha: float = 1.0
@export var end_alpha: float = 0.0

@onready var flipbook: AnimatedSprite2D = $Flipbook

func _ready():
	assert(texture != null, "Assign the healing PNG to 'texture' in the inspector for VFX_HealShimmer.")
	add_to_group("self_despawn")

	# Always use a brand-new SpriteFrames to avoid shared-resource leftovers
	var frames := SpriteFrames.new()

	var anim_name := "default"
	if not frames.has_animation(anim_name):
		frames.add_animation(anim_name)
	frames.set_animation_loop(anim_name, false)
	frames.set_animation_speed(anim_name, max(1.0, fps))

	var frame_w := int(texture.get_width() / max(1, hframes))
	var frame_h := int(texture.get_height() / max(1, vframes))
	var total := hframes * vframes

	for i in total:
		var cx := i % hframes
		var cy := i / hframes
		var atlas := AtlasTexture.new()
		atlas.atlas = texture
		atlas.region = Rect2(cx * frame_w, cy * frame_h, frame_w, frame_h)
		frames.add_frame(anim_name, atlas)

	flipbook.sprite_frames = frames
	flipbook.play(anim_name)

	# Nice presentation: start transparent → pulse → fade
	modulate.a = start_alpha
	scale = Vector2.ONE
	z_index = 999  # keep above actors

	var duration := float(total) / frames.get_animation_speed(anim_name)
	duration = max(0.016, duration)

	var tw := create_tween().set_parallel(false)
	tw.tween_property(self, "modulate:a", mid_alpha, duration * 0.25)
	tw.tween_property(self, "scale", Vector2(scale_pulse, scale_pulse), duration * 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "modulate:a", end_alpha, duration * 0.25)

	await tw.finished
	queue_free()
