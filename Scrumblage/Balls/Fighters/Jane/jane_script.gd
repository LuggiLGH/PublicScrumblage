extends BehaviourScript
@onready var meter_manager = $"../MeterManager"
@onready var sneaky = $"../Sneaky"

var stealthed=false
var stealthed_mod=0.0
var invisistab=0.0

func _ready():
	super()
	
	meter_manager.meter_empty.connect(stealth_end)
	
	
func stealth_activate():
	if stealthed==false:
		ball.add_to_group("Invisible")
		stealthed_mod=0.0
		stealthed=true
		#sc.set_base_stat("HitProcessor.immune",true)
		sc.set_base_stat("Ball.dodge_rate",0.5)
		#ball.set_collision_layer_value(6,false)
		#ball.set_collision_layer_value(7,false)
		ball.set_modulate(Color("ffffff7e"))
		sc.set_base_stat("Ball.velocity",950)
		sc.set_base_stat("HitboxDamager.crit_chance",1.0)
		#sc.set_base_stat("ClashBouncer.ignore_clash",true)
		
		sneaky.aggress=true
		sc.set_base_stat("Mood.trigger_chance",0.35)
		#sc.set_base_stat("Rotater.rotation_rate",12)
		


func stealth_end():
	ball.remove_from_group("Invisible")
	
	sc.set_base_stat("Ball.dodge_rate",0.0)
	#sc.set_base_stat("HitProcessor.immune",false)
	stealthed=false
	
	#sc.set_base_stat("ClashBouncer.ignore_clash",false)
	#ball.set_collision_layer_value(6,true)
	#ball.set_collision_layer_value(7,true)
	ball.set_modulate(Color("ffffff"))
	sc.set_base_stat("Ball.velocity",700)
	sc.set_base_stat("HitboxDamager.crit_chance",0.0)
	
	sneaky.aggress=false
	sc.set_base_stat("Mood.trigger_chance",0.1)
	#sc.set_base_stat("Rotater.rotation_rate",7)
	

func _physics_process(delta):
	if HitstopManager.hitstopped:
		return
	if stealthed:
		meter_manager.lose_meter(20*delta)
	else:
		meter_manager.gain_meter(2*delta) 
	
	if meter_manager.is_full():
		stealth_activate()

func hit_process(data):
	var attacker=data["ATTACKER"]
	var victim=data["VICTIM"]
	var stab_gain=30
	
	if attacker!=ball:
		return
	
	if stealthed:
		stab_gain/=2.0
	if victim.is_in_group("AntiInteract"):
		return
	if !victim.is_in_group("Main"):
		meter_manager.gain_meter(stab_gain*Global.ALT_SCALE)
		if stealthed:
			stealthed_mod+=1*Global.ALT_SCALE
	else:
		meter_manager.gain_meter(stab_gain)
		if stealthed:
			stealthed_mod+=1
