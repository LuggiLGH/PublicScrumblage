extends Node
@onready var hitbox:WeaponHitbox = get_parent()
@export var ball:BallBodyBase
@export var rotater:Rotater
@export var damage:int=3.0
@export var knockback:float=70
@export var self_knockback:float=35
@export var crit_chance:float=0.05
@export var crit_multiplier:float=2.0
@export var hitstop_override:float=-1.0

@export var cleave:bool=false

signal angulize
signal crit

func _ready():
	hitbox.hit_ball.connect(direct_hit)
	hitbox.hit_weapon.connect(weapon_clash_bounce)
	

func weapon_clash_bounce(weapon_hitbox:WeaponHitbox):
	var enemy_ball = weapon_hitbox.ball
	var dir = (enemy_ball.global_position.direction_to(ball.global_position)).normalized()
	#print(dir)
	ball.set_velocity(dir*ball.get_velocity().length())
	flipper()
	SoundQueue.play("res://Sounds/collision-epee_B_minor.wav",1.0,0.9)


func direct_hit(body:BallBodyBase):
	if body.team==ball.team:
		return
	var dir = (ball.global_position.direction_to(body.global_position)).normalized()

	var dealt_damage=damage
	
	var data_dict={"DAMAGE":dealt_damage,
		"ATTACKER":ball,
		"VICTIM":body,
		"KNOCKBACK":knockback,
		"DIRECTION":dir,
		"SELF_KNOCKBACK":self_knockback,
		"CRIT_CHANCE":crit_chance,
		"CRIT_MULTIPLIER":crit_multiplier,
		"TYPE":"WEAPON"}
	if hitstop_override !=-1:
		data_dict["HITSTOP_OVERRIDE"]=hitstop_override
		
	EventManager.hit.emit(data_dict)
	if cleave==false:
		flipper()
	


func flipper():
	rotater.angular_velocity *=-1.0
	angulize.emit(sign(rotater.angular_velocity))
