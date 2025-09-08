#extends Control
#class_name CharacterPanel
#
#@onready var name_label: Label = $MainPanel/MainVBox/HeaderPanel/MarginContainer/EXPHBox/CharacterName
#@onready var level_label: Label = $MainPanel/MainVBox/HeaderPanel/MarginContainer/EXPHBox/LevelValue
#@onready var current_xp_label: Label = $MainPanel/MainVBox/Info/InfoVBox/MarginContainer/HBoxContainer/CurrentXPLabel
#@onready var xp_needed_Label: Label = $MainPanel/MainVBox/Info/InfoVBox/MarginContainer/HBoxContainer/XPNeededLabel 
#@onready var xp_progressbar: ProgressBar = $MainPanel/MainVBox/Info/InfoVBox/EXPProgressBar
#
#var _name: String
#var _experience: int
#var _experience_to_next_level: int
#var _level: int
#
#var _total_xp := 0
#
#func initialize(character: Character) -> void:
	#
	#_name = character.name
	#_experience = character.current_experience
	#_level = character.level
	#_experience_to_next_level = character.experience_to_next_level
#
#func _ready():
	#name_label.text = _name
	#level_label.text = str(_level)
	#
	#xp_progressbar.min_value = 0
	#xp_progressbar.max_value = _experience_to_next_level
	#xp_progressbar.value = _experience
	#
	#xp_needed_Label.text = str(_experience_to_next_level)
	#current_xp_label.text = str(_experience)
#
#func animate_experience_gain(xp_gain: int, xp_gain_speed := 60) -> void:
	#_total_xp = 0
#
	#var gain_timer := Timer.new()
	#gain_timer.one_shot = false
	#gain_timer.wait_time = 0.05
	#add_child(gain_timer)
#
	#gain_timer.timeout.connect(func ():
		#var remaining = xp_gain - _total_xp
		#if remaining <= 0:
			#gain_timer.stop()
			#gain_timer.queue_free()
			#return
#
		#var gain_step := int(max(1, min(xp_gain_speed * gain_timer.wait_time, remaining)))
		#_total_xp += gain_step
		#_experience += gain_step
		#
		#while _experience >= _experience_to_next_level:
			#_experience -= _experience_to_next_level
			#_level += 1
			#_experience_to_next_level = RewardSystem.get_experience_to_next_level(_level)
#
		#update_display()
	#)
#
	#gain_timer.start()
#
#func update_display():
	#level_label.text = str(_level)
	#current_xp_label.text = str(_experience)
	#xp_needed_Label.text = str(_experience_to_next_level)
	#
	#xp_progressbar.value = _experience
	#xp_progressbar.max_value = _experience_to_next_level
