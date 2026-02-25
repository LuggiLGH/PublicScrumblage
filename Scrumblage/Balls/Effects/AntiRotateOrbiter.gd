extends Node
@export var extra_rotation:float = 0.0
@export var anti_rotate_target:Node
var rot_track:float=0.0

func _process(delta):
	if HitstopManager.hitstopped:
		return
		
	rot_track+=extra_rotation*delta
	anti_rotate_target.rotation = -anti_rotate_target.get_parent().rotation +rot_track 
