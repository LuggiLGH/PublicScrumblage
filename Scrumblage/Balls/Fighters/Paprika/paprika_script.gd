extends BehaviourScript
@onready var meter_manager = $"../MeterManager"
@onready var contact_damager = $"../ContactDamager"
@onready var health_manager = $"../HealthManager"
var max_p=99
var clone_resource = load("res://Balls/Fighters/Paprika/ball_paprika_clone.tscn")
@onready var autogain: Node = $Autogain

func _ready():
	super()
	spawn_list.append(ball)
	ball.bounce.connect(bounce_gain)
	EventManager.critter.connect(crit_effect)
	meter_manager.meter_full.connect(duplicate_power)
	
	if ball.skin=="Summer":
		$"../StatsUI/BallStatDisplay/VsSplash/SPLASHART/TextureRect".visible=false
		$"../StatsUI/BallStatDisplay/VsSplash/SPLASHART/SummerRect".visible=true
		$"../Visuals/Default/Default".texture = load("res://Balls/Fighters/Paprika/Default_1.png")
		$"../Visuals/Hurt/Hurt".texture = load("res://Balls/Fighters/Paprika/Hurt_1.png")
		$"../StatsUI/BallStatDisplay/BattleBar/Icon".texture = load("res://Balls/Fighters/Paprika/Default_1.png")
		$"../Visuals/Default/Default/SummerHat".visible=true
		$"../Visuals/Hurt/Hurt/SummerHat".visible=true
func bounce_gain():
	return
	meter_manager.gain_meter(5)
	
func bounce_gain_mini():
	return
	meter_manager.gain_meter(1)
	
func hit_process(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var id = data["ID"]
	var type = data["TYPE"]
	if victim.is_in_group("AntiInteract"):
		return
	
	if victim==ball:
		if (id=="VEEGRAPPLE" or type.has("Explosion") ) and ball.skin=="Default":
			$"../Visuals/Default/Default".texture=load("res://Balls/Fighters/Paprika/PaprikaBald.png")
			$"../Visuals/Hurt/Hurt".texture=load("res://Balls/Fighters/Paprika/PaprikaBaldHurt.png")
			bald_flag=true
			$"../StatsUI/BallStatDisplay/BattleBar/Icon".texture=load("res://Balls/Fighters/Paprika/PaprikaBald.png")
var bald_flag=false


func crit_effect(critter:BallBodyBase):
	if critter==ball:
		meter_manager.gain_meter(100)
		
func duplicate_power():
	meter_manager.clear_meter()
	if spawn_list.size()>=max_p:
		return
	
	var clone:BallBodyBase = spawn_thing(clone_resource)
	clone.bounce_wall.connect(bounce_gain_mini.unbind(1))
	for i in spawn_list:
		i.get_node("ContactDamager").ignore_list=spawn_list
	
	clone.get_node("HealthManager").max_health=(max(1,int(health_manager.health/2.0)))
	clone.get_node("HealthManager").update_health(max(1,int(health_manager.health/2.0)))
	await clone.ready
	
	
	clone.set_velocity(ball.get_velocity())
	
	if bald_flag:
		clone.get_node("Visuals").get_node("Default").get_node("Default").texture = load("res://Balls/Fighters/Paprika/PaprikalingBald.png")
		clone.get_node("Visuals").get_node("Hurt").get_node("Hurt").texture = load("res://Balls/Fighters/Paprika/PaprikalingBald.png")
	elif ball.skin=="Summer":
		clone.get_node("Visuals").get_node("Default").get_node("Default").texture = load("res://Balls/Fighters/Paprika/Seagull_1.png")
		clone.get_node("Visuals").get_node("Hurt").get_node("Hurt").texture = load("res://Balls/Fighters/Paprika/Seagull_1.png")
		
