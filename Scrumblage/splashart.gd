extends Control

@export var name_sound:AudioStream
@export var name_text:String="Mandalyn"
@onready var alignment_chart = $AlignmentChart

func _ready():
	add_to_group("SplashArt")
