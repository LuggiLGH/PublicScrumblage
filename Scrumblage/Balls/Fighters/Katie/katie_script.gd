extends BehaviourScript
@onready var meter_manager = $"../MeterManager"
@onready var weapon_hitbox = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox"
@onready var rotater = $"../Rotater"

var turret_types:Dictionary = {"Shooter":preload("res://Balls/Fighters/Katie/k_turret.tscn"),
"Cutter":preload("res://Balls/Fighters/Katie/k_cutter.tscn"),
"Healer":preload("res://Balls/Fighters/Katie/k_healer.tscn")

}
var my_turrets:Array = []
func _ready():
	
	super()
	
	weapon_hitbox.hit_ball.connect(hit_turret)
	ball.tree_exiting.connect(clear_turrets)
	
func clear_turrets():
	for i in my_turrets:
		i.queue_free()

var heal_amount=6
func hit_turret(target:BallBodyBase):
	if target.is_in_group("Robot") and target.team==ball.team:
		if target.stat_controller.get_stat("HealthManager.health")==null:
			return
		if target.stat_controller.get_stat("HealthManager.health")< target.stat_controller.get_stat("HealthManager.max_health"):
			target.stat_controller.set_base_stat("HealthManager.health",target.stat_controller.get_stat("HealthManager.health")+heal_amount)
			
			#StatusEffectManager.set_effect(target,"HEALING",6)
			rotater.flipper()
			var dir = (target.global_position.direction_to(ball.global_position)).normalized()

			ball.set_velocity(dir*ball.get_velocity().length())
			SoundQueue.play("res://Sounds/Tf2 SFX Wrench.wav",1.0,0.5)
	
			HitstopManager.set_histop(0.1)

func hit_process(data):
	var attacker = data.get("ATTACKER",null)
	var victim = data.get("VICTIM",null)
	var id = data.get("ID",null)
	var crit = data.get("CRIT",false)
	return

func remove_turret(turret):
	my_turrets.erase(turret)
	return
var turret_pos=0
func ability():
	var turret_type = ""
	var turr_types=turret_types.keys()
	turr_types.shuffle()
	
	
	turret_type=turr_types[turret_pos%turr_types.size()]
	turret_pos+=1
	if my_turrets.size()>=3:
		my_turrets.pop_front().queue_free()
	
	if turret_type=="":
		return
	
	meter_manager.clear_meter()
	var clone:BallBodyBase = spawn_thing(turret_types[turret_type],false)
	clone.global_position=ball.global_position
	var rand_dir=ball.global_position.direction_to(Global.center)
	rand_dir=-rand_dir
	clone.global_position+=rand_dir*200
	for i in my_turrets:
		electricity_wall(clone,i)
		
	my_turrets.append(clone)
	clone.prefreeze_l_velocity=rand_dir
	clone.tree_exiting.connect(remove_turret.bind(clone))
	clone.hitstop_effect(ball.freezed)
	ball.get_parent().call_deferred("add_child",clone)
	#ball.get_parent().add_child(clone)
	await clone.ready
	clone.set_team(ball.team)
	clone.get_node("TurretScript").katie=ball

var scrap_boost=0.0
func scrap_meter():
	SoundQueue.play("res://Sounds/Quake_ammo_pickup_remastered.wav")
	scrap_boost+=75
	#StatusEffectManager.set_effect(ball,"BARRIER",5)
	
func _physics_process(delta):
	if !Global.can_act(ball) or ball.freezed:
		return
		
	if scrap_boost>0.0:
		var boost_amt = 15
		var extra_gain = min(boost_amt*delta,max(0,scrap_boost-boost_amt*delta))
		scrap_boost-=extra_gain
		meter_manager.gain_meter(extra_gain)
		
	#wave_pattern+=delta*25
	meter_manager.gain_meter(7.5*delta) 
	#toggle_timer+=delta
	
	
	if meter_manager.is_full():
		ability()
	
	
	
	return
	var wait=5.0
	if toggle!=true:
		wait=1.75
		
	if toggle_timer+sin(wave_pattern)*0.65>wait:
		lazer_toggle.emit(!toggle)
	else:
		lazer_toggle.emit(toggle)
		
	if toggle_timer>=wait:
		toggle=!toggle
		toggle_timer=0.0
		lazer_toggle.emit(toggle)
		
var wave_pattern=0.0
var toggle=true
var toggle_timer=0.0
var wall=preload("res://Balls/Fighters/Katie/electrowall.tscn")
signal lazer_toggle

func electricity_wall(turret_a,turret_b):
	var new_wall=wall.instantiate()
	lazer_toggle.connect(new_wall.toggle)
	ball.get_parent().call_deferred("add_child",new_wall)
	new_wall.toggle(toggle)
	new_wall.call_deferred("set_wall",turret_a,turret_b)
	new_wall.attacker = ball
