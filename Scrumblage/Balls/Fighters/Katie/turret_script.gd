extends Node

@onready var ball = $".."
@onready var rotater = $"../Rotater"
var counter=0.0
var bullet_res = preload("res://Balls/Fighters/Katie/KatBullet.tscn")


func _ready():
	return

func _physics_process(delta):
	counter+=delta
	if counter>3.25:
		shoot()


func shoot():
	counter=0.0
	var dir =Vector2.RIGHT.rotated(rotater.rotation)
	var newb = bullet_res.instantiate()
	newb.hitstop_effect(ball.freezed)
	newb.team=ball.team
	newb.global_position=$"../Rotater/WeaponVisual".global_position
	ball.get_parent().call_deferred("add_child",newb)
	
	await newb.ready
	newb.set_velocity(dir*1750)
