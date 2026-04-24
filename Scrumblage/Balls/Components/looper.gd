extends Node
var timer:float=0.0
@export var active:bool=true
@export var delay_time :float= 0.3
@export var added_rand_time :float = 0.0
signal trigger

var target_time:float

func _ready():
	target_time=(delay_time+randf()*added_rand_time)
	
func _process(delta):
	if HitstopManager.hitstopped or !active:
		return
	timer+=delta
	if timer>target_time:
		timer=0.0
		trigger.emit()
		target_time=delay_time+(randf()*added_rand_time)

func set_delay(val):
	delay_time=val
	target_time=(delay_time+randf()*added_rand_time)
	
