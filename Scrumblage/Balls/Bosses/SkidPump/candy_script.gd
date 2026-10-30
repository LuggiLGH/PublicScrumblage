extends BehaviourScript


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	ball.bounce_ball.connect(bounceeat)
	
	
	var spawnsound="res://Balls/Bosses/SkidPump/Candy Throw 1.mp3"
	if randf()>0.3:
		spawnsound="res://Balls/Bosses/SkidPump/Candy Throw 2.mp3"
	elif randf()>0.6:
		spawnsound="res://Balls/Bosses/SkidPump/Candy Throw 3.mp3"
	SoundQueue.play(spawnsound,1,2)


func bounceeat(vall):
	if vall.is_in_group("Main") and vall.team != ball.team:
		SoundQueue.play("res://Balls/Bosses/SkidPump/Candy Heal.mp3",1,3)
		StatusEffectManager.set_effect(ball.creator_ball,vall,"INSTAHEAL",10)
		StatusEffectManager.set_effect(ball.creator_ball,vall,"HEALING",10)
		ball.queue_free()
