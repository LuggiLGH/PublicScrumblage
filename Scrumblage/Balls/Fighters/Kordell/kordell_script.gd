extends Node

@onready var ball = $".."
@onready var contact_damager = $"../ContactDamager"
@onready var hit_processor = $"../HitProcessor"
@onready var health_manager = $"../HealthManager"
@onready var visuals = $"../Visuals"
@onready var meter_manager = $"../MeterManager"

var stat_controller:StatController

var time:float=0.0

func _ready():
	stat_controller=ball.stat_controller
	#EventManager.critted.connect(got_crit)
	#ball.bounce.connect(gain_speed)
	EventManager._successfully_damaged_.connect(impact)
	#hit_processor.damaged.connect(halt)
	meter_manager.meter_full.connect(activate)
	ball.bounce.connect(bounce_gain)
	#
#func got_crit(critted):
	#if critted==ball:
		#stack=0

func bounce_gain():
	meter_manager.gain_meter(2.5)
	update_scale()

	
func impact(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	if attacker!=ball:
		return
	if victim.team!=ball.team:
		#if active==false:
			#meter_manager.gain_meter(10)
			#stack=min(5,stack)
		
		update_scale()

func update_scale():
	#stat_controller.set_base_stat("ContactDamager.contact_damage",3+21*pow(scale_val(),2.3))
	#stat_controller.set_base_stat("ContactDamager.crit_chance",0.175*pow(scale_val(),2.0))
	#print(stat_controller.base_stats)
	stat_controller.set_base_stat("Ball.velocity",400+2500*scale_val())

func scale_val():
	return max(1.0,float(meter_manager.meter)*1.3/float(meter_manager.max_meter) )


func activate():
	return

func end():
	return
	

func _physics_process(delta):
	if ball.freezed:
		return
	
	time+=1
	if time>0 and ball.linear_velocity.length()>700:
		time=0.0
			
		var visual=$"../Visuals/Default".duplicate()
		get_parent().get_parent().add_child(visual)
		visual.z_index=-1
		visual.position=ball.global_position
			
		var tween=get_tree().create_tween()
		tween.set_trans(Tween.TRANS_QUAD)
		tween.set_ease(Tween.EASE_OUT)

		visual.modulate.a=0.9
			
			
		tween.tween_property(visual, "modulate:a", 0.0, 0.3*pow(scale_val(),2))
		tween.parallel().tween_property(visual, "scale", Vector2(0.3, 0.3), 0.3*pow(scale_val(),2))

		tween.finished.connect(visual.queue_free)
		
		
