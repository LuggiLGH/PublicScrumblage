extends AnimationPlayer
@onready var v_bod:VisualBody=get_parent()

var hurttime
@export var ball:BallBodyBase

func _ready():
	play("Default")
	ball.got_hit.connect(hurt_visual)
	EventManager.critted.connect(crit_visual)

func hurt_visual():
	play("Hurt")
	
	hurttime=Time.get_ticks_usec()
	var tracktime=hurttime
	v_bod.add_quake(1.0)
	await get_tree().create_timer(0.4).timeout
	if !is_instance_valid(ball):
		return
	if tracktime!=hurttime:
		return
	play("Default")
	
func crit_visual(body):
	if body==ball:
		v_bod.add_quake(3.4)
