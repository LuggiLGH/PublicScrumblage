extends Control

@export var name_sound:AudioStream
@export var name_text:String="Mandalyn"
@export var grid_value :Vector2=Vector2(0,0)
func _ready():
	add_to_group("SplashArt")
