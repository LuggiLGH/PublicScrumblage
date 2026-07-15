extends BehaviourScript
signal collected
var partner:BallBodyBase
@onready var health_manager = $"../HealthManager"

func _ready():
	super()
	ball.bounce_ball.connect(check_friend)

func _on_area_2d_body_entered(body):
	if health_manager.health==health_manager.max_health:
		return
	if body is BallBodyBase:
		if body.is_in_group("SPCandy"):
			collected.emit()
			StatusEffectManager.set_effect(ball,ball,"HEALING",2)
			body.queue_free()

func check_friend(bounced_ball:BallBodyBase):
	if bounced_ball == partner:
		ball.data_transfer.emit({"ID":"SP_TOUCH"})
