extends Node2D
@export var ball:BallBodyBase
var stat_controller:StatController

func _ready():
	
	stat_controller=ball.stat_controller
	stat_controller.stat_changed.connect(update_stats)
	stat_controller.set_base_stat("WeaponHolder.scale",scale)
	

func update_stats(stat_name,new_val):
	match stat_name:
		"WeaponHolder.scale":
			scale=new_val
