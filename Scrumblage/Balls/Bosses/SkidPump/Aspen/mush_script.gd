extends BehaviourScript

var lifetime:float=2.4
var _lifetime:float=lifetime

func _ready():
	super()
	if randf()>0.5:
		$"../Visuals/Default/Default".texture = load("res://Balls/Bosses/SkidPump/Aspen/Shrooms2.png")
func _physics_process(delta: float) -> void:
	if HitstopManager.hitstopped:return
	_lifetime-=delta
	if sc:
		sc.set_base_stat("Ball.ball_scale",pow(clampf(_lifetime/lifetime,0,1),0.5))
	if _lifetime<=0:
		ball.queue_free()
		
	
func hit_process(data:Dictionary):
	if data.ATTACKER == ball:
		StatusEffectManager.set_effect(ball.creator_ball,data.VICTIM,
		"MUSHROOM",2)

	
