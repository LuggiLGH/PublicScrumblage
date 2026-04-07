extends BehaviourScript

@onready var contact_damager = $"../ContactDamager"
@onready var hit_processor = $"../HitProcessor"
@onready var health_manager = $"../HealthManager"
@onready var visuals = $"../Visuals"
@onready var meter_manager = $"../MeterManager"


var froggy_resource = load("res://Balls/Fighters/Hyla/ball_froggy.tscn")
var stack:int=0
var max_stack=25
var time:float=0.0

func _ready():
	super()
	ball.data_transfer.connect(powerup_boost)
	EventManager.critted.connect(got_crit)
	ball.bounce.connect(gain_speed)
	hit_processor.damaged.connect(halt)
	update_scale()
	$GainHurt.gained.connect(update_scale)
	
	
func powerup_boost(data):
	var id = data["ID"]
	if id=="HYLAPOWER":
		set_stack(stack+2)
	return

func got_crit(critted):
	if critted==ball:
		set_stack(0)


func halt(dmg,critted):
	await get_tree().process_frame
	set_stack(stack-int(dmg*2))

func gain_speed():
	set_stack(stack+1)
	update_scale()
	EventManager.shake.emit(0.2*pow(scale_val(),2.5))
	
	SoundQueue.play("res://Sounds/bounce-cartoon-boing-spring-sound-short_E.wav",0.85+0.5*scale_val(),1.0)
	
	

func set_stack(val):
	stack=max(min(max_stack,val),0)
	update_scale()

func update_scale():
	if stack==max_stack:
		$"../StatsUI/BallStatDisplay/BLABEL".text="MAX"
	else:
		$"../StatsUI/BallStatDisplay/BLABEL".text=str(int(scale_val()*100))+"%"
		
	sc.set_base_stat("ContactDamager.crit_chance",0.3*scale_val())
	sc.set_base_stat("ContactDamager.contact_damage",2+10*pow(scale_val(),1.5))
	sc.set_base_stat("Ball.bounce_speed_boost",400+stack*65)

func scale_val():
	return (float(stack)/float(max_stack) )

var ball_spawn_count=2

func activate():
	update_scale()
	#ball.set_velocity(ball.get_velocity().normalized()*(ball.velocity+180))
	meter_manager.lose_meter(100)
	
	var count=ball_spawn_count
	while count>0:
		count-=1
		var clone:BallBodyBase = spawn_thing(froggy_resource)
		clone.global_position=ball.global_position
		var rand_dir=Global.get_random_direction()
		clone.global_position+=rand_dir*35
		
		clone.ready.connect(move_ball.bind(clone))
		ball.get_parent().call_deferred("add_child",clone)
		
	
	for i in spawn_list:
		i.get_node("ContactDamager").ignore_list=spawn_list
	
		if i!=ball:
			
			var rand_dir=Global.get_random_direction()
	
func move_ball(clone):
	var rand_dir=Global.get_random_direction()
	clone.set_velocity(rand_dir)
	
func remove_clone(clone):
	spawn_list.erase(clone)

func _physics_process(delta):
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
			visual.modulate.a=0.9
			
			tween.tween_property(visual, "modulate:a", 0.0, 0.1+0.4*pow(scale_val(),2))
			tween.parallel().tween_property(visual, "scale", Vector2(0.15, 0.15), 0.1+0.4*pow(scale_val(),2))

			tween.finished.connect(visual.queue_free)
	
	if meter_manager.is_full():
		activate()
		
