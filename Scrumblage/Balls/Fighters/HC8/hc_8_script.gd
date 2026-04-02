extends BehaviourScript
const BALL_HC_8_CLONE_FIRE = preload("uid://b3un5n5s5e5op")
const BALL_HC_8_CLONE_HEALING = preload("uid://b04ucsdoyprvv")
const BALL_HC_8_CLONE_LIGHTNING = preload("uid://dc0xoouorh2xp")
const BALL_HC_8_CLONE_FREEZE = preload("uid://dhx0td7tmwnjl")

@onready var contact_damager = $"../ContactDamager"

var spawn_delay :float = 10.0
var counter : float = spawn_delay
var clone_list=[]


@onready var meter_manager = $"../MeterManager"
@onready var health_manager = $"../HealthManager"



func _ready():
	super()
	#ball.starter.connect(spawn_clone)
	ball.tree_exiting.connect(clear_clones)
	
	meter_manager.set_meter(100)
	
func hit_process(data):
	var victim = data["VICTIM"]
	var attacker = data["ATTACKER"]
	var damage = data["DAMAGE"]
	var id = data["ID"]
	
	if victim.is_in_group("AntiInteract"):
		return
	if attacker==ball:
		var gain :float= 20
		if !victim.is_in_group("Main"):
			gain=gain*Global.ALT_SCALE
		for i in clone_list:
			i.data_transfer.emit({"ID":"MAIN_HIT","GAIN":gain})
	
	
	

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

	meter_manager.gain_meter(5*delta) 
	
	if meter_manager.is_full():
		meter_manager.clear_meter()
		spawn_clone()
		#activate()
	
	


func update_resist():
	return
	if clone_list.size()>0:
		sc.set_base_stat("HitProcessor.damage_scale",max(0.01,1-0.5*clone_list.size()))
	else:
		sc.set_base_stat("Ball.velocity",650)
			
func spawn_clone():
	var res
	var num=randi_range(1,4)
	#num=3
	if num==1:
		res=BALL_HC_8_CLONE_FIRE
	elif num==2:
		res=BALL_HC_8_CLONE_HEALING
	elif num==3:
		res =BALL_HC_8_CLONE_FREEZE
	else:
		res=BALL_HC_8_CLONE_LIGHTNING
		
	
	var clone:BallBodyBase = res.instantiate()
	clone.position=ball.position
	clone.set_team(ball.team)
	clone_list.append(clone)
	clone.prefreeze_l_velocity=ball.get_velocity().normalized()
	contact_damager.ignore_list=clone_list
	clone.tree_exiting.connect(remove_clone.bind(clone))
	clone.get_node("HC8Script").base_ball=ball
	
	
		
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
