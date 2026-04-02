extends Node
class_name BehaviourScript
var sc :StatController
@onready var ball = get_parent()
@export var behaviour_active = true

func _ready():
	sc=ball.stat_controller
	sc.stat_changed.connect(update_stats)
	sc.set_base_stat("BehaviourScript.behaviour_active",true)
	EventManager._successfully_damaged_.connect(hit_process)

func hit_process(data):
	return

func delay(seconds:float):
	await STimer.delay_bs(seconds,self)
	return

func stall():
	await STimer.delay(0.1)
		
	return

func update_stats(stat_name,new_val):
	match stat_name:
		"BehaviourScript.behaviour_active":
			behaviour_active=new_val
			if new_val==true:
				process_mode=Node.PROCESS_MODE_INHERIT
			else:
				process_mode=Node.PROCESS_MODE_DISABLED
