class_name AudioManager
extends Node

# Music players
var music_player: AudioStreamPlayer
var sfx_player: AudioStreamPlayer

# Audio buses
var master_bus: int = AudioServer.get_bus_index("Master")
var music_bus: int = AudioServer.get_bus_index("Music") if AudioServer.get_bus_index("Music") != -1 else master_bus
var sfx_bus: int = AudioServer.get_bus_index("SFX") if AudioServer.get_bus_index("SFX") != -1 else master_bus

# Current music state
var current_music: AudioStream = null
var is_music_playing: bool = false

func _init():
	# Create music player
	music_player = AudioStreamPlayer.new()
	music_player.name = "MusicPlayer"
	music_player.bus = "Master"  # Will use appropriate bus if it exists
	add_child(music_player)
	
	# Create SFX player
	sfx_player = AudioStreamPlayer.new()
	sfx_player.name = "SFXPlayer"
	sfx_player.bus = "Master"  # Will use appropriate bus if it exists
	add_child(sfx_player)

func play_music(music_path: String, fade_in_duration: float = 1.0, loop: bool = true):
	"""Play background music with optional fade-in"""
	if music_path == "" or not ResourceLoader.exists(music_path):
		print("[AudioManager] Music file not found: ", music_path)
		return
	
	var audio_stream = load(music_path) as AudioStream
	if audio_stream == null:
		print("[AudioManager] Failed to load music: ", music_path)
		return
	
	# Don't restart if the same music is already playing
	if current_music == audio_stream and is_music_playing:
		return
	
	current_music = audio_stream
	music_player.stream = audio_stream
	
	# Set loop if supported
	if audio_stream is AudioStreamOggVorbis:
		audio_stream.loop = loop
	elif audio_stream is AudioStreamWAV:
		audio_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD if loop else AudioStreamWAV.LOOP_DISABLED
	
	music_player.play()
	is_music_playing = true
	
	# Fade in if requested
	if fade_in_duration > 0:
		music_player.volume_db = -80.0  # Start very quiet
		var tween = create_tween()
		tween.tween_property(music_player, "volume_db", 0.0, fade_in_duration)

func stop_music(fade_out_duration: float = 1.0):
	"""Stop background music with optional fade-out"""
	if not is_music_playing:
		return
	
	if fade_out_duration > 0:
		var tween = create_tween()
		tween.tween_property(music_player, "volume_db", -80.0, fade_out_duration)
		tween.tween_callback(func():
			music_player.stop()
			is_music_playing = false
			current_music = null
		)
	else:
		music_player.stop()
		is_music_playing = false
		current_music = null

func play_sfx(sfx_path: String, volume_db: float = 0.0):
	"""Play a sound effect"""
	if sfx_path == "" or not ResourceLoader.exists(sfx_path):
		print("[AudioManager] SFX file not found: ", sfx_path)
		return
	
	var audio_stream = load(sfx_path) as AudioStream
	if audio_stream == null:
		print("[AudioManager] Failed to load SFX: ", sfx_path)
		return
	
	# Create a temporary player for this SFX to allow overlapping sounds
	var temp_player = AudioStreamPlayer.new()
	temp_player.bus = "Master"
	temp_player.stream = audio_stream
	temp_player.volume_db = volume_db
	add_child(temp_player)
	
	temp_player.play()
	
	# Clean up when finished
	temp_player.finished.connect(func():
		temp_player.queue_free()
	)

func set_music_volume(volume_db: float):
	"""Set the music volume"""
	music_player.volume_db = volume_db

func set_sfx_volume(volume_db: float):
	"""Set the SFX volume (for future SFX, not currently playing ones)"""
	sfx_player.volume_db = volume_db

func pause_music():
	"""Pause the current music"""
	if is_music_playing:
		music_player.stream_paused = true

func resume_music():
	"""Resume paused music"""
	if is_music_playing:
		music_player.stream_paused = false

func get_is_music_playing() -> bool:
	"""Check if music is currently playing"""
	return is_music_playing and music_player.playing