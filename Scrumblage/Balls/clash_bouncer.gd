extends Node
class_name ClashBouncer
@onready var hitbox:Hitbox = get_parent()
@export var ball:BallBodyBase
@export var disable=false
##Use when it is a projectile and we want to change ownership of the hitbox
@export var projectile_deflect_teams = false
var stat_controller:StatController
signal clash

func _ready():
	hitbox.hit_weapon.connect(clash_bounce)
	stat_controller=ball.stat_controller
	stat_controller.stat_changed.connect(update_stats)
	stat_controller.set_base_stat("ClashBouncer.disable",disable)
	

func update_stats(stat_name,new_val):
	match stat_name:
		"ClashBouncer.disable":
			disable=new_val
			
			
func clash_bounce(weapon_hitbox):
	if disable:
		return
	var enemy_ball = weapon_hitbox.ball
	if enemy_ball.team==ball.team:
		return
	if hitbox.type=="PROJECTILE":
		ball.set_team(enemy_ball.team)
	var dir = (enemy_ball.global_position.direction_to(ball.global_position)).normalized()
	#print(dir)
	ball.set_velocity(dir*ball.get_velocity().length())
	SoundQueue.play("res://Sounds/collision-epee_B_minor.wav",1.0,0.5)
	clash.emit()
