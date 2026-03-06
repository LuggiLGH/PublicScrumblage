extends BehaviourScript

const BALL_HC_8_CLONE = preload("uid://b04ucsdoyprvv")
@onready var contact_damager = $"../ContactDamager"

var spawn_delay :float = 10.0
var counter : float = spawn_delay
var clone_list=[]

var wall=preload("res://Balls/Fighters/HC8/hc8_electrowall.tscn")
signal lazer_toggle

@onready var meter_manager = $"../MeterManager"


func electricity_wall(thing):
	var new_wall=wall.instantiate()
	lazer_toggle.connect(new_wall.toggle)
	ball.get_parent().call_deferred("add_child",new_wall)
	new_wall.toggle(toggle)
	new_wall.call_deferred("set_wall",ball,thing)
	meter_manager.meter_full.connect(activate)
	ball.tree_exiting.connect(clear_clones)
@onready var health_manager = $"../HealthManager"

func _ready():
	super()
	EventManager._successfully_damaged_.connect(hit_process)
	ball.starter.connect(spawn_clone)
	
func hit_process(data):
	var victim = data["VICTIM"]
	var attacker = data["ATTACKER"]
	var damage = data["DAMAGE"]
	
	if clone_list.has(victim):
		health_manager.decrease_health(damage)
	
var wave_pattern=0.0
var toggle=false
var toggle_timer=0.0

func activate():
	if clone_list.size()==0:
		return
	toggle=true
	lazer_toggle.emit(toggle)
	

@onready var cd = $"../StatsUI/BallStatDisplay/BattleBar/CD"

func _physics_process(delta):
	if !Global.can_act(ball) or ball.freezed:
		return
	#
	#counter+=delta
	#cd.value=(100.0*min(1.0,counter/spawn_delay))
	#if clone_list.size()<2:
		#if counter > spawn_delay:
			#spawn_clone()
			#counter=0.0
	
	if toggle==false:
		meter_manager.gain_meter(10*delta) 
		return
	
	var k_s=12
	for i:BallBodyBase in clone_list:
		var dir = ball.global_position.direction_to(i.global_position)
		ball.add_velocity(k_s*-dir)
		i.add_velocity(k_s*dir)
		
	meter_manager.lose_meter(30*delta) 
	
		
		
	if meter_manager.meter<=0.0:
		toggle=false
		lazer_toggle.emit(toggle)


func update_resist():
	return
	if clone_list.size()>0:
		sc.set_base_stat("HitProcessor.damage_scale",max(0.01,1-0.5*clone_list.size()))
		
	else:
		
		sc.set_base_stat("Ball.velocity",650)
			
func spawn_clone():
	var clone:BallBodyBase = BALL_HC_8_CLONE.instantiate()
	clone.position=ball.position
	clone.set_team(ball.team)
	clone_list.append(clone)
	clone.prefreeze_l_velocity=ball.get_velocity().normalized()
	contact_damager.ignore_list=clone_list
	clone.tree_exiting.connect(remove_clone.bind(clone))
	
	for i in clone_list:
		i.get_node("ContactDamager").ignore_list=clone_list
	
	electricity_wall(clone)
		
	clone.hitstop_effect(ball.freezed)
	ball.get_parent().call_deferred("add_child",clone)
	
	await clone.ready
	clone.set_velocity(ball.get_velocity())
	update_resist()


func remove_clone(clone):
	clone_list.erase(clone)
	update_resist()
	
@onready var hit_processor = $"../HitProcessor"

func clear_clones():
	for i in clone_list:
		i.queue_free()
