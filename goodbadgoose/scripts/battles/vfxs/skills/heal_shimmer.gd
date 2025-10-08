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

	# Build frames
	var frames: SpriteFrames = SpriteFrames.new()
	const ANIM: StringName = &"shimmer"
	frames.add_animation(ANIM)
	frames.set_animation_loop(ANIM, false)
	frames.set_animation_speed(ANIM, max(1.0, fps))

	var fw: int = texture.get_width() / max(1, hframes)
	var fh: int = texture.get_height() / max(1, vframes)

	for y in range(vframes):
		for x in range(hframes):
			var atlas := AtlasTexture.new()
			atlas.atlas = texture
			atlas.region = Rect2(x * fw, y * fh, fw, fh)
			frames.add_frame(ANIM, atlas)

	flipbook.sprite_frames = frames
	flipbook.centered = true
	flipbook.visible = true
	flipbook.play(ANIM)

	var total_frames: int = frames.get_frame_count(ANIM)
	if total_frames <= 0:
		push_warning("HealShimmer: total_frames = 0. Check hframes/vframes vs PNG.")
		total_frames = 1  # avoid zero duration

	var fps_safe: float = max(1.0, fps)
	var duration: float = float(total_frames) / fps_safe

	# Make it visually obvious the first time
	self.modulate.a = start_alpha
	self.scale = Vector2.ONE
	z_index = 999  # above sprites
	# If VFX lives under SpriteLayer/VFXLayer, this will render above actors

	var tw: Tween = create_tween().set_parallel(false)
	tw.tween_property(self, "modulate:a", mid_alpha, duration * 0.25)
	tw.tween_property(self, "scale", Vector2(scale_pulse, scale_pulse), duration * 0.5)\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "modulate:a", end_alpha, duration * 0.25)

	# Helpful debug once:
	print("HealShimmer at ", global_position, " frames:", total_frames, " fps:", fps_safe, " dur:", duration)

	await tw.finished
	queue_free()
