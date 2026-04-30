extends Node2D

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

var pointing=false
signal finish
func _ready() -> void:
	animated_sprite_2d.animation_finished.connect(finisher)
	animated_sprite_2d.visible=false
	
	
func finisher():
	finish.emit()
	
	animated_sprite_2d.visible=false
	pointing=false
	visible=false

func start():
	if pointing:
		return
	visible=true
	pointing=true
	animated_sprite_2d.visible=true
	animated_sprite_2d.play()
	await get_tree().create_timer(0.65).timeout
	SoundQueue.play("res://Sounds/weaponswap1.mp3")
