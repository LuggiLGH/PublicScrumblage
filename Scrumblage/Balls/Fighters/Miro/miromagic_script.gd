extends BehaviourScript
signal connected
@onready var bounce_count:int=2
@onready var special:bool=false
@onready var lvmax:bool=false
@onready var counter:int = 2
@onready var elecdmg:int = 2
@onready var behaviour_script = $"."
@onready var miro

func _ready():
	super()
	await delay(0.1)
	if lvmax==true:
		elecdmg=1
		bounce_count=3
	ball.bounce_wall.connect(bounced.unbind(1))

## If we are special, set our stats differently
func _physics_process(_delta):
	if lvmax==true:
		if counter>0:
			$"../Label".text = str(counter+1)
		else:
			$"../Label".text = ""
		sc.set_base_stat("Ball.ball_scale",2.0)
		sc.set_base_stat("Ball.velocity", 100)
		$"../Visuals/Default/BSprite/Color".color= Color(0.0, 0.97, 0.728, 1.0)
		$"../Visuals/Default/BSprite/Emitter".color= Color(0.0, 0.97, 0.728, 1.0)

func bounced():
	bounce_count-=1
	if bounce_count<=0:
		ball.set_wall_collide(false)

##Triggers when something get's damaged
func hit_process(data):
	var attacker = data["ATTACKER"]
	var victim = data["VICTIM"]
	##If we did the damage, then delete our bullet
	if attacker==ball:
		if is_instance_valid(miro):
			StatusEffectManager.set_effect(miro,victim,"ELECTRO",elecdmg)
		connected.emit()
		if lvmax==false:
			delete()
		else:
			if counter>0:
				counter-=1
			else:
				delete()

##Delete our bullet object
func delete():
	ball.queue_free()
