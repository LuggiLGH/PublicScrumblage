extends BehaviourScript
@onready var meter_manager = $"../MeterManager"
@onready var sneaky = $"../Sneaky"

var stealthed=false
var stealthed_mod=0.0
var invisistab=0.0

func _ready():
	super()
	
	meter_manager.meter_empty.connect(stealth_end)
	looper.trigger.connect(sapper)
	
func stealth_activate():
	if stealthed==false:
		
		sc.set_base_stat("ClashBouncer.ignore_clash",true)
		sc.set_base_stat("ClashBouncer.ignorable",true)
		SoundQueue.play("res://Balls/Fighters/Jane/Spy_cloak.wav",1,0.5)
		ball.add_to_group("Invisible")
		stealthed_mod=0.0
		stealthed=true
		sc.set_base_stat("Ball.dodge_rate",1)
		ball.set_modulate(Color("ffffff7e"))
		sc.set_base_stat("Ball.velocity",1050)
		sc.set_base_stat("HitboxDamager.crit_chance",1.0)
		
		sneaky.aggress=true
		sc.set_base_stat("Mood.trigger_chance",0.3)
		


func stealth_end():
	
	SoundQueue.play("res://Balls/Fighters/Jane/Spy_uncloak.wav",1,0.5)
	ball.remove_from_group("Invisible")
	
	sc.set_base_stat("Ball.dodge_rate",0.0)
	stealthed=false
	sc.set_base_stat("ClashBouncer.ignore_clash",false)
	sc.set_base_stat("ClashBouncer.ignorable",false)
	ball.set_modulate(Color("ffffff"))
	sc.set_base_stat("Ball.velocity",700)
	sc.set_base_stat("HitboxDamager.crit_chance",0.0)
	
	sneaky.aggress=false
	sc.set_base_stat("Mood.trigger_chance",0.1)
	

@onready var cd: TextureProgressBar = $"../StatsUI/BallStatDisplay/BattleBar/CD"
@onready var looper: Node = $Looper

func _physics_process(delta):
	cd.value=clampf(looper.timer/looper.target_time,0.0,1.0)*100
	if HitstopManager.hitstopped:
		return
	if stealthed:
		meter_manager.lose_meter(22.5*delta)
	else:
		meter_manager.gain_meter(3*delta) 
	
	if meter_manager.is_full():
		stealth_activate()
const JANE_SAPPER = preload("uid://d2p6udvyv7elk")

func sapper():
	var sapper = spawn_thing(JANE_SAPPER)
	sapper.set_velocity(Global.get_random_direction()*650)

func hit_process(data):
	var attacker=data["ATTACKER"]
	var victim=data["VICTIM"]
	var critted = data["CRIT"]
	var stab_gain=40
	
	if attacker!=ball:
		return
	
	if victim.is_in_group("AntiInteract"):
		return
	
	if stealthed:
		if critted:
			meter_manager.clear_meter()
	else:
		
		meter_manager.gain_meter(stab_gain*victim.get_value_scale())
