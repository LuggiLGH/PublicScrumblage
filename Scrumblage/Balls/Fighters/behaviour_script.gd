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
	ball.tree_exiting.connect(clear_list)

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

var spawn_list = []
func spawn_thing(res,auto_parent:bool=true)->BallBodyBase:
	
	var new_thing = res.instantiate()
	if auto_parent:
		ball.get_parent().add_child(new_thing)
	new_thing.hitstop_effect(ball.freezed)
	new_thing.set_team(ball.team)
	new_thing.global_position=ball.global_position
	new_thing.tree_exiting.connect(remove_from_list.bind(new_thing))
	spawn_list.append(new_thing)
	spawn_list_updated.emit()
	return new_thing

func remove_from_list(thing:BallBodyBase):
	spawn_list.erase(thing)
	spawn_list_updated.emit()

signal spawn_list_updated

func clear_list():
	for i in spawn_list:
		i.queue_free()


	
