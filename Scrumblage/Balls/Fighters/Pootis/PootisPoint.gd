extends Node2D

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D


signal finish
func _ready() -> void:
	animated_sprite_2d.animation_finished.connect(finisher)
	animated_sprite_2d.visible=false
	
	
func finisher():
	finish.emit()
	animated_sprite_2d.visible=false

func start():
	animated_sprite_2d.visible=true
	animated_sprite_2d.play()
