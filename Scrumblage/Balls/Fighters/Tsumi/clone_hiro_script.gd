extends BehaviourScript
@onready var meter_manager = $"../MeterManager"
@onready var weapon_hitbox = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox"
@onready var rotater = $"../Rotater"

@onready var hit_processor = $"../HitProcessor"

var f_res=load("res://Balls/Fighters/Hiro/Fireball.tscn")
var counter:float=0.0
var fb_dmg=2
func _ready():
	super()
	sc=ball.stat_controller
	
	await get_tree().process_frame
	sc.set_base_stat("WeaponHolder.scale",Vector2(1.85,1.85))
	sc.set_base_stat("HitboxDamager.damage",3)
	sc.set_base_stat("HitboxDamager.crit_chance",0.0)
	sc.set_base_stat("HitboxDamager.self_knockback",0.0)
		
	sc.set_base_stat("Ball.bounce_speed_boost",420)
	sc.set_base_stat("Rotater.bounce_spin_boost",8)
	sc.set_base_stat("Rotater.rotation_rate",2)
	sc.set_base_stat("Rotater.normalizer_rate",11)
	sc.set_base_stat("Rotater.cleave",true)
			
	sc.set_base_stat("Mood.trigger_chance",0.25)
	fb_dmg=3
	
	
	
		
	
func _physics_process(delta):
	if ball.freezed==true:
		return
	counter+=delta
	
	if counter>4:
		counter=0.0
		
		var dir = Global.dir_closest_ball(ball)
		if dir == Vector2.ZERO:
			dir = Vector2.RIGHT.rotated(rotater.rotation)
		var newf = f_res.instantiate()
		ball.get_parent().add_child(newf)
		var fs=newf.get_node("FireballScript")
		fs.fb_dmg=fb_dmg
		newf.hitstop_effect(ball.freezed)
		newf.set_team(ball.team)
		newf.set_velocity(dir*550)
		newf.global_position=ball.global_position
	
