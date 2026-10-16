extends BehaviourScript

var summon_list=[]
const CANDY = preload("uid://bo3ava7xg43lh")

var spawn_order=[preload("uid://c0l4nyu6jiu2j"),preload("res://Balls/Bosses/SkidPump/Dexter/ball_dexter.tscn")]
var global_timer = 0
func _ready():
	%CandyLoop.trigger.connect(throw_candy)
	await delay(1)
	var dex=spawn_thing(spawn_order[0])
	%Healthbar5.health_manager = dex.get_node("HealthManager")
	%Healthbar5._ready()

func throw_candy():
	var candy = spawn_thing(CANDY)
	candy.set_velocity(Global.get_random_direction()*900)
