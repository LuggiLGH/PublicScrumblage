extends Node


var center :Vector2

func dir_closest_ball(ball,dir):
	var group = get_tree().get_nodes_in_group("Balls")
	group.erase(ball)
	
	if !group.size()==0:
		var closest=group.front()
		if group.size()>=1:
				
			for i in group:
				if i.team!=ball.team and i!=closest and i.global_position.distance_to(closest.global_position)<ball.global_position.distance_to(closest.global_position):
					closest=i
					
		var future_pos = closest.global_position+closest.get_velocity()*0.15
		
		dir = ball.global_position.direction_to(future_pos)
	return dir
	
