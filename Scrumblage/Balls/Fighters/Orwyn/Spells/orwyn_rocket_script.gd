extends BehaviourScript
@onready var danger_zone = $"../DangerZone"
var boomed=false
func _ready():
	super()
	await delay(0.1)
	ball.bounce_wall.connect(boom.unbind(1))
	
		
func hit_process(data):
	var attacker=data["ATTACKER"]
	if attacker==ball and data["ID"]=="RocketContact":
		boom()

func boom():
	if boomed:
		return
	sc.set_base_stat("ContactRocket.active",false)
	$"../Visuals".visible=false
	Global.quake_trigger.emit(0.4)
	boomed=true
	$"../Boom2".global_position=ball.global_position
	$"../Boom2/AnimationPlayer".play("Boom")
	danger_zone.detect_tick()
	SoundQueue.play("res://Assets/deltarune explosion.mp3",1,0.7)
	sc.set_base_stat("RocketContact.active",true)
	await delay(0.3)
	sc.set_base_stat("RocketContact.active",false)
	
	await $"../Boom2/AnimationPlayer".animation_finished
	ball.queue_free()
