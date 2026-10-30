extends BehaviourScript


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	ball.bounce_ball.connect(bounceeat)


func bounceeat(vall):
	if vall.is_in_group("Main") and vall.team != ball.team:
		SoundQueue.play("res://Balls/Bosses/SkidPump/Num_Num_Num_Roblox_sound_effect.wav",1,0.7)
		StatusEffectManager.set_effect(ball.creator_ball,vall,"INSTAHEAL",10)
		StatusEffectManager.set_effect(ball.creator_ball,vall,"HEALING",5)
		ball.queue_free()
