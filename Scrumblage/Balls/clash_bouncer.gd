extends Node
class_name ClashBouncer
@onready var hitbox:Hitbox = get_parent()
@export var ball:BallBodyBase
@export var disable=false
@export var ignore_clash=false 
##Use when it is a projectile and we want to change ownership of the hitbox
@export var projectile_deflecter = false
var stat_controller:StatController
signal clash

func _ready():
	hitbox.hit_weapon.connect(clash_bounce)
	if ball!=null:
		stat_controller=ball.stat_controller
		stat_controller.stat_changed.connect(update_stats)
		stat_controller.set_base_stat("ClashBouncer.disable",disable)
		stat_controller.set_base_stat("ClashBouncer.ignore_clash",ignore_clash)
		stat_controller.set_base_stat("ClashBouncer.projectile_deflecter",projectile_deflecter)
	

func update_stats(stat_name,new_val):
	match stat_name:
		"ClashBouncer.disable":
			disable=new_val
		"ClashBouncer.ignore_clash":
			ignore_clash=new_val
		"ClashBouncer.projectile_deflecter":
			projectile_deflecter=new_val
			hitbox.set_collision_layer_value(7,new_val)
			
			
func clash_bounce(weapon_hitbox):
	if disable:
		return
	var enemy_ball = weapon_hitbox.ball
	if enemy_ball.team==ball.team:
		return
	if ball.is_in_group("Projectile"):
		if !ball.is_in_group("AntiDeflect"):
			ball.set_team(enemy_ball.team)
		
	if ignore_clash:
		return
	var dir = (enemy_ball.global_position.direction_to(ball.global_position)).normalized()
	
	ball.set_velocity(dir*ball.get_velocity().length())
	SoundQueue.play("res://Sounds/collision-epee_B_minor.wav",1.0,0.5)
	clash.emit()
