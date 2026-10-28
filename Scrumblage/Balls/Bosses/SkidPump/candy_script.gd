extends BehaviourScript


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	ball.bounce_ball.connect(bounceeat)


func bounceeat(vall):
	if vall.is_in_group("Main") and vall.team != ball.team:
		StatusEffectManager.set_effect(ball.creator_ball,vall,"INSTAHEAL",10)
		ball.queue_free()
