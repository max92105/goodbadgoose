extends Control
class_name CharacterPanel

@onready var name_label: Label = $MainPanel/MainVBox/HeaderPanel/MarginContainer/EXPHBox/CharacterName
@onready var level_label: Label = $MainPanel/MainVBox/HeaderPanel/MarginContainer/EXPHBox/LevelValue
@onready var current_xp_label: Label = $MainPanel/MainVBox/Info/InfoVBox/MarginContainer/HBoxContainer/CurrentXPLabel
@onready var xp_needed_Label: Label = $MainPanel/MainVBox/Info/InfoVBox/MarginContainer/HBoxContainer/XPNeededLabel 
@onready var xp_progressbar: ProgressBar = $MainPanel/MainVBox/Info/InfoVBox/EXPProgressBar

var _name: String
var _level: int
var _current_xp: int
var _xp_needed: int

func initialize(name : String, level: int, current_xp: int, xp_needed : int) -> void:
	_name = name
	_level = level
	_current_xp = current_xp
	_xp_needed = xp_needed

func _ready():
		name_label.text = _name
		level_label.text = str(_level)
		current_xp_label.text =  str(_current_xp)
		xp_needed_Label.text =  str(_xp_needed)
		
		xp_progressbar.min_value = 0
		xp_progressbar.max_value = _xp_needed
		xp_progressbar.value = _current_xp
