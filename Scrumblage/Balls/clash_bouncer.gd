extends Node
class_name ClashBouncer
@onready var hitbox:Hitbox = get_parent()
@export var ball:BallBodyBase
@export var disable=false
signal clash

func _ready():
	hitbox.hit_weapon.connect(clash_bounce)
	

func clash_bounce(weapon_hitbox):
	if disable:
		return
	var enemy_ball = weapon_hitbox.ball
	var dir = (enemy_ball.global_position.direction_to(ball.global_position)).normalized()
	#print(dir)
	ball.set_velocity(dir*ball.get_velocity().length())
	SoundQueue.play("res://Sounds/collision-epee_B_minor.wav",1.0,0.4)
	clash.emit()
