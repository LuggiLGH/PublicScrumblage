extends BehaviourScript
@onready var meter_manager = $"../MeterManager"
@onready var contact_damager = $"../ContactDamager"
@onready var health_manager = $"../HealthManager"
var max_p=15
var paprikalist=[]
var clone_resource = load("res://Balls/Fighters/Paprika/ball_paprika_clone.tscn")

func _ready():
	super()
	paprikalist.append(ball)
	tree_exiting.connect(clear_clones)
	ball.bounce_wall.connect(bounce_gain.unbind(1))
	EventManager.critter.connect(crit_effect)

func bounce_gain():
	meter_manager.gain_meter(3.5)
	
func bounce_gain_mini():
	meter_manager.gain_meter(1)
	
func hit_process(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var id = data["ID"]
	if victim.is_in_group("AntiInteract"):
		return
	var val:int
	if attacker==ball:
		val=25
	elif paprikalist.has(attacker):
		val=7.5
	if !victim.is_in_group("Main"):
		val=val*Global.ALT_SCALE
	meter_manager.gain_meter(val)
	
	
	if victim==ball:
		if id=="VEEGRAPPLE":
			$"../Visuals/Default".texture=load("res://Balls/Fighters/Paprika/PaprikaBald.png")
			$"../Visuals/Hurt".texture=load("res://Balls/Fighters/Paprika/PaprikaBaldHurt.png")
			bald_flag=true
			$"../StatsUI/BallStatDisplay/BattleBar/Icon".texture=load("res://Balls/Fighters/Paprika/PaprikaBald.png")
var bald_flag=false

func _physics_process(delta):
	if HitstopManager.hitstopped:
		return
		
	if meter_manager.is_full():
		duplicate_power()

func crit_effect(critter:BallBodyBase):
	if critter==ball:
		meter_manager.gain_meter(100)
		
func duplicate_power():
	if paprikalist.size()>=max_p:
		return
	meter_manager.clear_meter()
	
	var clone:BallBodyBase = clone_resource.instantiate()
	clone.position=ball.position
	paprikalist.append(clone)
	clone.prefreeze_l_velocity=ball.get_velocity().normalized()
	contact_damager.ignore_list=paprikalist
	clone.tree_exiting.connect(remove_clone.bind(clone))
	clone.bounce_wall.connect(bounce_gain_mini.unbind(1))
	for i in paprikalist:
		i.get_node("ContactDamager").ignore_list=paprikalist
	
	clone.hitstop_effect(ball.freezed)
	ball.get_parent().call_deferred("add_child",clone)
	
	await clone.ready
	
	clone.set_team(ball.team)
	clone.get_node("HealthManager").max_health=(max(1,int(health_manager.health/2.0)))
	clone.get_node("HealthManager").set_health(max(1,int(health_manager.health/2.0)))
	clone.set_velocity(ball.get_velocity())
	
	if bald_flag:
		clone.get_node("Visuals").get_node("Default").texture = load("res://Balls/Fighters/Paprika/PaprikalingBald.png")
		clone.get_node("Visuals").get_node("Hurt").texture = load("res://Balls/Fighters/Paprika/PaprikalingBald.png")
	
		
func remove_clone(clone):
	paprikalist.erase(clone)

func clear_clones():
	for i in paprikalist:
		i.queue_free()
