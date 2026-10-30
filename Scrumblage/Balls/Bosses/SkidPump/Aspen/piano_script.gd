extends BehaviourScript


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	SoundQueue.play("res://Balls/Bosses/SkidPump/Aspen/pianosmash.wav",1,0.8)
	%AnimationPlayer.play("Fall")
	await %AnimationPlayer.animation_finished
	ball.queue_free()
	

func piano_damage():
	%BulletHitbox.detect_tick()
