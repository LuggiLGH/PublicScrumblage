extends Node

signal set_stop
var timer:float


func set_histop(val:float):
	timer=max(timer,val)
	if timer==0:
		set_stop.emit(false)
	else:
		set_stop.emit(true)
		
	

func _physics_process(delta):
	if timer>0.0:
		timer=max(0,timer-delta)
		if timer==0:
			set_stop.emit(false)
