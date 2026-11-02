extends BehaviourScript


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	%ClashBouncer.clash.connect(destroy)
	$"../Visuals/Default/Default".modulate = [Color.AQUA,Color.RED,Color.SEA_GREEN,Color.MEDIUM_PURPLE,Color.ORANGE,Color.YELLOW].pick_random()
	%ClashBouncer.clash.connect(destroy)
	
func destroy():
	SoundQueue.play("res://Balls/Fighters/Xeb/minecraft-harp_C.wav")
	ball.queue_free()
	

func hit_process(data:Dictionary):
	if data.ATTACKER==ball:
		StatusEffectManager.set_effect(ball.creator_ball,data.VICTIM,"SLEEPING",0.5)
		destroy()
		#ball.queue_free()
