extends BehaviourScript
var counter:float=0.0
@onready var rotater = $"../Rotater"
var res=load("res://Balls/Fighters/MAI/sawblade_ball.tscn")
signal vacumn
func _ready():
	super()
	tree_exiting.connect(clear_list)
	
	EventManager.critter.connect(crit_spawn)

func hit_process(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	if attacker==ball and data["ID"]=="Mic":
		if spawn_list.size()>0:
			$"../Visuals/CPUParticles2D".emitting=true
		vacumn.emit(ball,victim)
		
func crit_spawn(critter):
	if critter==ball:
		spawn_saw()
		meter_manager.clear_meter()

func spawn_saw():
	var dir = Vector2.RIGHT.rotated(rotater.rotation)
	var newf = spawn_thing(res)
	newf.global_position = %RotNode.global_position
	newf.set_velocity(dir*1000)
	
	var script = newf.get_node("SawbladeScript")
	vacumn.connect(script.vacc)
var spawning_saw=false
func spawn_saw_sequence():
	%Rotater.aiming = true
	spawning_saw=true
	sc.set_base_stat("Ball.velocity",60)
	sc.set_base_stat("Hitbox.active",false)
	sc.set_base_stat("SawHitbox.active",true)
	%WeaponHitbox.visible=false
	%SawWeapon.visible=true
	%SawPlayer.play("BringOutSaw")
	await %SawPlayer.animation_finished
	spawning_saw=false
	sc.set_base_stat("Ball.velocity",650)
	sc.set_base_stat("Hitbox.active",true)
	%WeaponHitbox.visible=true
	%SawWeapon.visible=false
	%Rotater.aiming = false

func mid_spawn():
	spawn_saw()
	sc.set_base_stat("SawHitbox.active",false)

func _physics_process(delta):
	if HitstopManager.hitstopped:
		return
	
	gain_rate=10 + 20*(1.0-%HealthManager.health_scale())
	%SawPlayer.speed_scale = 1+2*clampf((gain_rate-15)/15.0,0.0,1.0)
	if !spawning_saw:
		meter_manager.gain_meter(gain_rate*delta)
	if meter_manager.is_full():
		meter_manager.clear_meter()
		spawn_saw_sequence()
	%RechargeLabel.text="Recharge: "+str(round(gain_rate*10.0)/10.0)
@onready var meter_manager = $"../MeterManager"
var gain_rate:float=15
