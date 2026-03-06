extends BehaviourScript

@onready var contact_damager = $"../ContactDamager"
@onready var hit_processor = $"../HitProcessor"
@onready var health_manager = $"../HealthManager"
@onready var visuals = $"../Visuals"
@onready var meter_manager = $"../MeterManager"
@onready var cast = $"../Ability/RayCast2D"
@onready var line = $"../Ability/Line2D"
@onready var scast = $"../Ability/ShapeCast2D"

var time: float = 0.0
var point_paths = []
var zip_targets = []
var exit_position
var exit_direction
var zip_data = {"ID":"BLITZ","TYPE":"BLITZ","CRIT_CHANCE":1.0,"CRIT_MULTIPLIER":1.5,"DAMAGE":4,"HITSTOP_OVERRIDE":0.45}
var blitz_count: int = 6
var in_a_row = 0
var hit_confirm = false

func _ready():
	super()
	zip_data["ATTACKER"] = ball
	sc = ball.stat_controller
	EventManager._successfully_damaged_.connect(impact)
	meter_manager.meter_full.connect(activate)

func impact(data):
	if data["ATTACKER"] != ball:
		return
	if data["ID"] != "BLITZ":
		return
	var victim = data["VICTIM"]
	if victim.team == ball.team:
		return
	
	if victim.is_in_group("AntiInteract"):
		return
		
	if victim.is_in_group("Main"):
		meter_manager.meter = 85
		in_a_row += 1
		hit_confirm = true
	else:
		meter_manager.meter = max(35,meter_manager.meter)
		in_a_row += 1
		hit_confirm = true
	update_scale()

func update_scale():
	sc.set_base_stat("Ball.velocity",1000.0+2250.0*pow(scale_val(),1.5))

func scale_val():
	return pow(min(1.0,float(meter_manager.meter)/float(meter_manager.max_meter)),1.5)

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
	time += 1
	if time > 0 and ball.linear_velocity.length() > 700:
		time = 0.0
		var visual = $"../Visuals/Default".duplicate()
		get_parent().get_parent().add_child(visual)
		visual.z_index = -1
		visual.position = ball.global_position
		var tween = get_tree().create_tween()
		tween.set_trans(Tween.TRANS_QUAD)
		tween.set_ease(Tween.EASE_OUT)
		visual.modulate.a = 0.9
		var dur = 0.3 * pow(scale_val(),2)
		tween.tween_property(visual,"modulate:a",0.0,dur)
		tween.parallel().tween_property(visual,"scale",Vector2(0.3,0.3),dur)
		tween.finished.connect(visual.queue_free)

func pre_calc_path():
	point_paths.clear()
	zip_targets.clear()
	hit_confirm = false
	calc_loop(ball.global_position,ball.get_velocity().normalized(),max(4,blitz_count))
	line.clear_points()
	for p in point_paths:
		line.add_point(line.to_local(p))
	ball.global_position = exit_position
	ball.set_velocity(exit_direction * ball.get_velocity().length())
	bloop_line()
	SoundQueue.play("res://Sounds/blitz.wav",1,1)
	HitstopManager.set_histop(0.3)
	var main_targets = []
	for i in zip_targets:
		var data = zip_data.duplicate()
		data["VICTIM"] = i
		if i.is_in_group("Main"):
			main_targets.append(i)
		else:
			data["CRIT_CHANCE"] = 0.0
			data["DAMAGE"] = 4
		EventManager.hit.emit(data)
	if main_targets.size() > 0:
		await get_tree().physics_frame
		await get_tree().physics_frame
		if !hit_confirm:
			in_a_row = 0
	else:
		in_a_row = 0

func bloop_line():
	line.visible = true
	line.width = 0
	var tween = create_tween()
	tween.tween_property(line,"width",55.0,0.08).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(line,"width",2.0,0.12).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tween.tween_property(line,"modulate:a",0.0,0.2)
	tween.tween_callback(func():
		line.visible = false
		line.modulate.a = 1.0
	)

func calc_loop(position,direction,count):
	point_paths.append(position)
	cast.global_position = position
	scast.global_position = position
	set_cast(direction)
	cast.force_raycast_update()
	scast.force_shapecast_update()
	var point = cast.get_collision_point()
	point = point + point.direction_to(Global.center)
	var normal = cast.get_collision_normal()
	normal = Vector2(round(normal.x),round(normal.y))
	for i in range(scast.get_collision_count()):
		var collided = scast.get_collider(i)
		if !(collided is BallBodyBase):
			continue
		if collided.team == ball.team:
			continue
		if !zip_targets.has(collided):
			zip_targets.append(collided)
	var new_dir
	if normal.x != 0.0:
		new_dir = Vector2(-direction.x,direction.y)
	else:
		new_dir = Vector2(direction.x,-direction.y)
	count -= 1
	if count >= 0:
		calc_loop(point,new_dir,count)
		return
	exit_position = (position + point) / 2.0
	exit_direction = direction
	point_paths.append(exit_position)

func set_cast(dir):
	cast.target_position = dir * 1500
	scast.target_position = dir * 1500
