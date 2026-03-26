extends BehaviourScript
@onready var meter_manager = $"../MeterManager"

var jump_timer:float=0.0
func _ready():
	super()
	ball.bounce.connect(shake)
	ball.bounce_wall.connect(land_check)
	
	
	sc.set_base_stat("ContactDamager.enabled",false)
	
func shake():
	Global.quake_trigger.emit(0.25)


func _physics_process(delta):
	if HitstopManager.hitstopped:return
	
	meter_manager.gain_meter(20*delta)
	if meter_manager.is_full():
		meter_manager.clear_meter()
		fall_down()
	
	if falling:
		jump_timer+=delta
		sc.set_base_stat("Hitbox.monitoring", ball.get_velocity().y>0.0)
		sc.set_base_stat("Ball.gravity_scale",sc.get_stat("Ball.gravity_scale")+1*delta)
	
		
		var visual=$"../Visuals/Default".duplicate()
		get_parent().get_parent().add_child(visual)
		visual.z_index=-1
		visual.position=ball.global_position
		visual.scale*=$"../Visuals".scale
		var tween=get_tree().create_tween()
		tween.set_trans(Tween.TRANS_QUAD)
		tween.set_ease(Tween.EASE_OUT)
		visual.modulate.a=0.9
		
				
		tween.tween_property(visual, "modulate:a", 0.0, 0.7)
		tween.parallel().tween_property(visual, "scale", Vector2(0.05, 0.05), 0.7)

		tween.finished.connect(visual.queue_free)
	
	

func fall_down():
	jump_timer=0.0
	SoundQueue.play("res://Sounds/Heavy_battlecry05.wav",0.8)
	sc.set_base_stat("HitProcessor.immune",true)
	sc.set_base_stat("HitProcessor.knockback_scale",0.0)
	sc.set_base_stat("Ball.gravity_scale",1)
	
	sc.set_base_stat("Ball.mass",9)
	sc.set_base_stat("Mood.disabled",true)
	
	await get_tree().physics_frame
	
	#ball.set_collision_mask_value(5, false)
	var jump_dir = (Global.dir_closest_ball(ball)+Vector2.UP*2.0)/3.0
	ball.set_velocity(jump_dir*(1200))
	falling=true


var falling=false
func land_check(wall):
	if wall.name=="Ground" and falling and jump_timer>0.5:
	
		SoundQueue.play("res://Assets/deltarune explosion.mp3",1,0.7)
		falling=false
		
	
		sc.set_base_stat("Ball.mass",3)
		sc.set_base_stat("Hitbox.monitoring",false)
		sc.set_base_stat("HitProcessor.knockback_scale",0.7)
		sc.set_base_stat("HitProcessor.immune",false)
		sc.set_base_stat("Ball.gravity_scale",1)
		sc.set_base_stat("Mood.disabled",false)
		
		#ball.set_collision_mask_value(5, true)
		HitstopManager.set_histop(0.25)
		
		Global.quake_trigger.emit(1)
		ball.set_velocity(ball.get_velocity().normalized()*550)
