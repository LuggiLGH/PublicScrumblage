extends BehaviourScript
signal connected
@onready var bounce_count:int=2
@onready var special:bool=false
@onready var lvmax:bool=false
@onready var counter:int = 3
@onready var elecdmg:int = 1
@onready var behaviour_script = $"."
var speed:int = 300
var scale:float = 2.5

func _ready():
	super()

var cooldown:bool = false
func reducestats():
	if cooldown==true:
		return
	cooldown=true
	speed -= 10
	scale -= 0.1
	await delay(0.2)
	cooldown=false

## If we are special, set our stats differently
func _physics_process(_delta):
	sc.set_base_stat("Ball.ball_scale",scale)
	sc.set_base_stat("Ball.velocity", speed)
	$"../Visuals/Default/BSprite/Color".color= Color(0.958, 0.945, 0.0, 1.0)
	$"../Visuals/Default/BSprite/Emitter".color= Color(0.958, 0.945, 0.0, 1.0)
	reducestats()

	if scale <= 0.1:
		delete()

##Triggers when something get's damaged
func hit_process(data):
	var attacker = data["ATTACKER"]
	var victim = data["VICTIM"]
	##If we did the damage, then delete our bullet
	if attacker==ball:
		StatusEffectManager.set_effect(ball,victim,"ELECTRO",elecdmg)
		scale-=0.1
		connected.emit()


##Delete our bullet object
func delete():
	ball.queue_free()
