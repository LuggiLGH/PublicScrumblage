extends Node

@onready var ball = $".."
@onready var contact_damager = $"../ContactDamager"
@onready var hit_processor = $"../HitProcessor"
@onready var health_manager = $"../HealthManager"
@onready var visuals = $"../Visuals"
@onready var meter_manager = $"../MeterManager"


var stack:int=0
var max_stack=15
var time:float=0.0
var active=false

func _ready():
	EventManager.critted.connect(got_crit)
	ball.bounce.connect(gain_speed)
	ball.bounce_ball.connect(impact)
	hit_processor.damaged.connect(halt)
	meter_manager.meter_full.connect(activate)
func got_crit(critted):
	if critted==ball:
		stack=0


func halt(dmg,critted):
	stack=max(0,stack-int(dmg))
	#stack=0.0
	update_scale()

func gain_speed():
	stack=min(max_stack,stack+1)
	update_scale()
	if active==false:
		meter_manager.gain_meter(5)
	
func impact(impacted:BallBodyBase):
	if impacted.team!=ball.team and active==false:
		if active==false:
			meter_manager.gain_meter(10)
		stack=min(4,stack)
		update_scale()

func update_scale():
	contact_damager.contact_damage=3+21*pow(scale_val(),2.0)
	ball.velocity=400+stack*65
	contact_damager.crit_chance=0.175*pow(scale_val(),2.0)

func scale_val():
	return (float(stack)/float(max_stack) )


func activate():
	if active==false:
		
		stack=min(max_stack,max(4,stack+3))
		update_scale()
		ball.set_velocity(ball.get_velocity().normalized()*(ball.velocity+180))
		active=true
		$"../HitProcessor".immune=true
		ball.set_collision_layer_value(6,false)
		ball.set_collision_layer_value(7,false)
		ball.set_modulate(Color.BLUE)


func end():
	$"../HitProcessor".immune=false
	active=false
	ball.set_collision_layer_value(6,true)
	ball.set_collision_layer_value(7,true)
	ball.set_modulate(Color("ffffff"))
	

func _physics_process(delta):
	if active:
		meter_manager.lose_meter(1.35)
		if meter_manager.meter<=0:
			end()
			active=false
		
	if stack>4:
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

			if active:
				visual.set_modulate(Color.DODGER_BLUE)
			visual.modulate.a=0.9
			
			
			tween.tween_property(visual, "modulate:a", 0.0, 0.4*pow(scale_val(),2))
			tween.parallel().tween_property(visual, "scale", Vector2(0.3, 0.3), 0.4*pow(scale_val(),2))

			tween.finished.connect(visual.queue_free)
		
		
