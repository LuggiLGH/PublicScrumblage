extends BehaviourScript

@onready var contact_damager = $"../ContactDamager"
@onready var hit_processor = $"../HitProcessor"
@onready var health_manager = $"../HealthManager"
@onready var visuals = $"../Visuals"
@onready var meter_manager = $"../MeterManager"

var time:float=0.0

func _ready():
	super()
	zip_data["ATTACKER"]=ball
	sc=ball.stat_controller
	#EventManager.critted.connect(got_crit)
	#ball.bounce.connect(gain_speed)
	EventManager._successfully_damaged_.connect(impact)
	#hit_processor.damaged.connect(halt)
	meter_manager.meter_full.connect(activate)
	#ball.bounce.connect(bounce_gain)
	#
#func got_crit(critted):
	#if critted==ball:
		#stack=0


	
func impact(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var id = data["ID"]
	if attacker!=ball:
		return
	if victim.team!=ball.team:
		if victim.is_in_group("Main"):
			if id == "BLITZ":
				meter_manager.meter=80
				in_a_row+=1
				hit_confirm=true
			else:
				
				meter_manager.gain_meter(7.5)
			
			update_scale()
		

func update_scale():
	#sc.set_base_stat("ContactDamager.contact_damage",3+21*pow(scale_val(),2.3))
	#sc.set_base_stat("ContactDamager.crit_chance",0.175*pow(scale_val(),2.0))
	#print(sc.base_stats)
	sc.set_base_stat("Ball.velocity",1000.0+2250.0*pow(scale_val(),1.5))

func scale_val():
	return pow(min(1.0,float(meter_manager.meter)/float(meter_manager.max_meter) ),1.5)


func activate():
	meter_manager.clear_meter()
	pre_calc_path()

func end():
	return
	

func _physics_process(delta):
	if ball.freezed:
		return
	
	
	meter_manager.gain_meter(10*delta)
	update_scale()
	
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
		
@onready var cast = $"../Ability/RayCast2D"
@onready var line = $"../Ability/Line2D"

var point_paths = []
var zip_targets = []
var exit_position
var exit_direction
@onready var scast = $"../Ability/ShapeCast2D"
var zip_data = {"ID":"BLITZ","TYPE":"BLITZ","CRIT_CHANCE":1.0,"CRIT_MULTIPLIER":1.5,"DAMAGE":4,"HITSTOP_OVERRIDE":0.45}
var blitz_count:int = 6
var in_a_row=0
var hit_confirm=false

func pre_calc_path():
	point_paths.clear()
	zip_targets.clear()
	calc_loop(ball.global_position,ball.get_velocity().normalized(),max(4,blitz_count))

	#var start = point_paths.pop_front()
	#line.global_position=start
	#print(point_paths)
	line.clear_points()
	for p in point_paths:
		line.add_point(line.to_local(p))
	ball.global_position=exit_position
	ball.set_velocity(exit_direction*ball.get_velocity().length())
	bloop_line()
	SoundQueue.play("res://Sounds/blitz.wav",1,1)
	HitstopManager.set_histop(0.3)
	hit_confirm=false
	var hit_check=false
	for i in zip_targets:
		var data = zip_data.duplicate()
		data["VICTIM"]=i
		if i.is_in_group("Main"):
			hit_check=true
		else:
			data["CRIT_CHANCE"]=0.0
			data["DAMAGE"]=4
		EventManager.hit.emit(data)
	
	await STimer.delay(0.01)
	if hit_check==false or hit_confirm==false:
		in_a_row=0
	print(in_a_row)
		
		
	
func bloop_line():
	line.visible = true
	line.width = 0

	var tween = create_tween()

	tween.tween_property(line, "width", 55.0, 0.08)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_OUT)

	tween.tween_property(line, "width", 2.0, 0.12)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN)

	tween.tween_property(line, "modulate:a", 0.0, 0.2)

	tween.tween_callback(func():
		line.visible = false
		line.modulate.a = 1.0)
	
func calc_loop(position,direction,count):
	point_paths.append(position)
	cast.global_position = position
	scast.global_position=position
	
	set_cast(direction)
	cast.force_raycast_update()
	scast.force_shapecast_update()

	
	var point=cast.get_collision_point()
	point = point+point.direction_to(Global.center)
	
	var normal = cast.get_collision_normal()
	normal = Vector2(round(normal.x),round(normal.y))
	
	for i in range(scast.get_collision_count()):
		var collided = scast.get_collider(i)
		if !(collided is BallBodyBase):
			continue
		if collided.team==ball.team:
			continue
		if !zip_targets.has(collided):
			zip_targets.append(collided)
	
	var new_dir
	if normal.x!=0.0:
		new_dir = Vector2(-direction.x,direction.y)
	else:
		new_dir = Vector2(direction.x,-direction.y)
	
	count-=1
	if count>=0:
		calc_loop(point,new_dir,count)
		return
	exit_position = (position + point) /2.0
	exit_direction=direction
	point_paths.append(exit_position)
	

func set_cast(dir):
	cast.target_position = dir * 1500
	scast.target_position = dir*1500
	return
