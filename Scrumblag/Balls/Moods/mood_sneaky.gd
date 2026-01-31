extends Mood
@export var rotater:Rotater
@export var aggress:bool=false
var trigger_time

@onready var resource = load("res://Assets/sneaky.png")


func _ready():
	trigger_behaviour.connect(behaviour)


func behaviour():
	trigger_time=Time.get_ticks_usec()
	var tracktime=trigger_time
	await get_tree().create_timer(0.4+0.2*randf()).timeout
	if tracktime!=trigger_time:
		return
	var closest
	var group = get_tree().get_nodes_in_group("Balls")
	group.erase(ball)
	if group.size()==0:
		return
		
	closest=group.front()
	if group.size()>=1:
		for i in group:
			if i.team!=ball.team and i!=closest and i.global_position.distance_to(closest.global_position)<ball.global_position.distance_to(closest.global_position):
				closest=i
				
		var future_pos = closest.global_position+closest.get_velocity()*0.15
		var dir = ball.global_position.direction_to(future_pos)
		if !aggress:
			dir*=-1
		ball.set_velocity(dir*(ball.get_velocity().length()+45))
		if rotater:
			rotater.spin_bounce_boost()
		
		PopUpManager.emote_effect(ball,resource,effect_offset)
