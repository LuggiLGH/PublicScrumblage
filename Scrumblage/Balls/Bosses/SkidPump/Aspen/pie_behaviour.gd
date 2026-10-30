extends BehaviourScript

var bounce_count=2

func hit_process(data:Dictionary):
	if data.ATTACKER == ball:
		StatusEffectManager.set_effect(ball.creator_ball,data.VICTIM,
		"MUSHROOM",1)


func _ready():
	super()
	ball.bounce_wall.connect(bounced.unbind(1))
	
		
func bounced():
	bounce_count-=1
	if bounce_count<=0:
		ball.set_wall_collide(false)
