extends BehaviourScript


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	%AnimationPlayer.play("Fall")
	await %AnimationPlayer.animation_finished
	ball.queue_free()
	

func piano_damage():
	%BulletHitbox.detect_tick()
