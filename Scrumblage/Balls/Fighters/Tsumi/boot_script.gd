extends BehaviourScript
#
#var bounce_count=5
func _ready():
	super()

	
	

func hit_process(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	if attacker==ball:
		ball.queue_free()
	#ball.bounce_wall.connect(bounced.unbind(1))
#
#func bounced():
	#bounce_count-=1
	#if bounce_count<=0:
		#ball.set_collision_mask_value(1,false)
