extends BehaviourScript
var counter:float=0.0
@onready var rotater = $"../Rotater"
var res=load("res://Balls/Fighters/BishBosch/sawblade_ball.tscn")
signal vacumn
func _ready():
	super()
	tree_exiting.connect(clear_list)
	
	EventManager.critter.connect(crit_spawn)

func hit_process(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var type = data["TYPE"]
	if attacker==ball:
		if spawn_list.size()>0:
			$"../Visuals/TeamColor/CPUParticles2D".emitting=true
		vacumn.emit(ball,victim)
		
func crit_spawn(critter):
	if critter==ball:
		spawn_saw()
		meter_manager.clear_meter()

func spawn_saw():
	
	var dir = Vector2.RIGHT.rotated(rotater.rotation)
	var newf = spawn_thing(res)
	
	await newf.ready
	newf.set_velocity(dir*800)
	
	var script = newf.get_node("SawbladeScript")
	vacumn.connect(script.vacc)
	
		
func _physics_process(delta):
	if HitstopManager.hitstopped:
		return
	meter_manager.gain_meter(gain_rate*delta)
	gain_rate+=0.175*delta
	if meter_manager.is_full():
		meter_manager.clear_meter()
		spawn_saw()
	rlabel.text="Recharge: "+str(round(gain_rate*10.0)/10.0)
@onready var rlabel = $"../StatsUI/BallStatDisplay/BattleBar/RechargeLabel"
@onready var meter_manager = $"../MeterManager"
var gain_rate:float=10
