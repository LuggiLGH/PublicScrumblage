extends "res://Balls/Fighters/Sword/sword_script.gd"


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	sc=ball.stat_controller
	sc.stat_changed.connect(update_stats)
	sc.add_alias("BehaviourScript.behaviour_active", "BehaviourScript.behaviour_active")
	sc.set_base_stat("BehaviourScript.behaviour_active",true)
	EventManager._successfully_damaged_.connect(hit_process)
	ball.tree_exiting.connect(clear_list)
	ball.set_skin.connect(update_skin)

func increase_stack():
	
	#meter_manager.lose_meter(30)
	stacks+=1
	
	sc.set_base_stat("HitboxDamager.damage",stacks)
	
	
	weapon_visual.modulate = Color.WHITE.lerp(Color.RED,min(1.0,stacks/16.0))
