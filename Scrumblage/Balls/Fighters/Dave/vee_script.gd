extends BehaviourScript
@onready var health_manager = $"../HealthManager"
@onready var grapple_transform = $"../Rotater/GrappleTransform"
@onready var rotater = $"../Rotater"
@onready var aggressive = $"../Aggressive"
@onready var danger_zone = $"../DangerZone"
@onready var counter_arms = $"../CounterArms"
@onready var counter_face = $"../Visuals/Counter"

@onready var meter_manager = $"../MeterManager"

var fb_dmg=1
var grappling:BallBodyBase=null
var countering=false

func _ready():
	super()
	counter_arms.visible=false
	counter_face.visible=false
	health_manager.health_changed.connect(update_scale)
	ball.bounce_wall.connect(slam_check)
	ball.tree_exiting.connect(grab_died)
	$CounterLooper.trigger.connect(counter)
	
	sc.set_base_stat("Hitbox.collision_disabled",true)

var cooldown:float=0.0

func _physics_process(delta):
	if ball.freezed:
		return
	if countering:
		return
	if grappling!=null:
		var visual=$"../Visuals/Default".duplicate()
		get_parent().get_parent().add_child(visual)
		visual.z_index=-1
		visual.position=ball.global_position
				
		var tween=get_tree().create_tween()
		tween.set_trans(Tween.TRANS_QUAD)
		tween.set_ease(Tween.EASE_OUT)

		visual.modulate.a=0.9
		tween.tween_property(visual, "modulate:a", 0.0, 0.3)
		tween.parallel().tween_property(visual, "scale", Vector2(0.3, 0.3), 0.3)

		tween.finished.connect(visual.queue_free)
		return
		
	
	
	
	
		
	
func counter():
	if !Global.can_act(ball) or countering or grappling:
		return
	
	var dir = Global.dir_closest_ball(ball)
	if dir == Vector2.ZERO:
		return
	ball.set_velocity(dir*(ball.get_velocity().length()))
	
	sc.add_modifier("HitProcessor.crit_immune",2,true,"VeeCounter")
	sc.add_modifier("Ball.velocity",1,0.65,"VeeCounter")
	meter_manager.gain_meter(8.5)
	countering=true
	#sc.add_modifier("Ball.linear_velocity",1,0.35,"VeeCountering")
	counter_arms.visible=true
	counter_face.visible=true
	sc.set_base_stat("HitProcessor.damage_scale",0.01)
	await delay(0.6)
	uncounter()
	
func uncounter():
	if countering==true:
		sc.remove_modifier("VeeCounter")
		sc.set_base_stat("HitProcessor.damage_scale",1)
		counter_arms.visible=false
		counter_face.visible=false
		countering=false
		#sc.remove_modifier("VeeCountering")
		cooldown=0.0


func hit_process(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var dmg = data["DAMAGE"]
	var id = data["ID"]
	if health_manager.health>0:
		if attacker==ball:
			StatusEffectManager.set_effect(ball,victim,"BURNING",1,{"SOURCE":ball})
			#if countering and attacker.group=="Main":
				#if danger_zone.get_overlapping_bodies().has(victim):
					#grapple(victim)
			if id == "VEEGRAPPLE":
				var dmg_bonus = data.get("MISC").get("BURN")
				StatusEffectManager.set_effect(ball,victim,"BURNING",1+max(0,(dmg_bonus/10.0*7.0)),{"SOURCE":ball})
		
		if victim==ball:
			
			if countering:
				if attacker is BallBodyBase:
					for thing in danger_zone.get_overlapping_bodies():
						if thing.team==attacker.team and !thing.is_in_group("AntiGrapple") and !thing.is_in_group("AntiInteract"):
							grapple(thing)
							return
			meter_manager.gain_meter(dmg*0.8)
		
@onready var grapple_sprite = $"../Visuals/Grapple"



func grapple(victim):
	if grappling!=null:
		return
	SoundQueue.play("res://Sounds/hurt_sfx.wav")
	ball.add_to_group("AntiGrapple")
	uncounter()
	$"../Rotater/GrappleTransform/GrabHand".visible=true
	grappling=victim
	grappling.tree_exiting.connect(clear_grapple)
	var b_state_controller:StatController=victim.stat_controller
	b_state_controller.add_modifier("Global.Enabled",0,false,"VeeGrapple")
	#b_state_controller.add_modifier("HitProcessor.immune",2,false,"VeeGrapple")
	grapple_transform.remote_path=victim.get_path()
	var dir = ball.global_position.direction_to(victim.global_position)
	rotater.rotation=dir.angle()
	rotater.angular_velocity=25
	rotater.prefreeze_a_velocity=25
	sc.set_base_stat("HitProcessor.immune",true)
	sc.set_base_stat("ContactDamager.enabled",false)
	sc.set_base_stat("Ball.gravity_scale",1.65)
	sc.set_base_stat("Mood.disabled",true)
	#ball.set_collision_mask_value(5,false)
	sc.set_base_stat("Ball.mass",3)
	grapple_sprite.visible=true
	sc.set_base_stat("Hitbox.collision_disabled",false)
	await get_tree().physics_frame
	var jump_dir = (ball.get_velocity().normalized()+Vector2.UP*2.0)/3.0
	ball.set_velocity(jump_dir*(950+400*(meter_manager.meter/100.0)))
	
func free_grabbed():
	if grappling!=null:
		#ball.set_collision_mask_value(5,true)
		sc.set_base_stat("Ball.mass",1)
		sc.set_base_stat("Hitbox.collision_disabled",true)
		grapple_transform.remote_path=NodePath()
		grapple_sprite.visible=false
		ball.remove_from_group("AntiGrapple")
	
		grappling.stat_controller.remove_modifier("VeeGrapple")

func slam_check(wall):
	if wall.name=="Ground" and grappling!=null:
		grappling.tree_exiting.disconnect(clear_grapple)
		$"../Boom2".global_position=ball.global_position
		$"../Boom2/AnimationPlayer".play("Boom")
		SoundQueue.play("res://Assets/deltarune explosion.mp3",1,0.7)
		var bodies = danger_zone.get_overlapping_bodies()
		bodies.erase(ball)
		bodies.erase(grappling)
		grapple_damage(grappling)
		#await get_tree().process_frame
		free_grabbed()
		
		for i in bodies:
			if !i is BallBodyBase:
				continue
			if i.team==ball.team:
				continue
			grapple_damage(i)
		
		clear_grapple()
		
func grab_died():
	free_grabbed()
	ball.set_collision_mask_value(5,true)
	sc.set_base_stat("Hitbox.collision_disabled",true)
	grapple_transform.remote_path=NodePath()
	sc.set_base_stat("Ball.gravity_scale",0.0)
	grappling=null
	countering=false
	sc.set_base_stat("Mood.disabled",false)
	
	meter_manager.clear_meter()
	$"../Rotater/GrappleTransform/GrabHand".visible=false
	
	sc.set_base_stat("HitProcessor.immune",false)
	sc.set_base_stat("ContactDamager.enabled",true)
	
	
func grapple_damage(victim):
	var dir = ball.global_position.direction_to(victim.global_position)
	var dmg_bonus = int(10*pow(meter_manager.meter/100.0,1))
	var data_dict={"DAMAGE":5+dmg_bonus,
				"ATTACKER":ball,
				"VICTIM":victim,
				"KNOCKBACK":380,
				"DIRECTION":dir,
				"SELF_KNOCKBACK":ball.get_velocity().length(),
				"CRIT_CHANCE":1.0,
				"CRIT_MULTIPLIER":2,
				"TYPE":["EXPLOSION"],
				"SFX":"",
				"ID":"VEEGRAPPLE",
				"MISC":{"BURN":dmg_bonus}}
				
	
	
	EventManager.hit.emit(data_dict)

func clear_grapple():
	grapple_sprite.visible=false
	sc.set_base_stat("Ball.gravity_scale",0.0)
	grappling=null
	countering=false
	sc.set_base_stat("Mood.disabled",false)
	await get_tree().physics_frame
	meter_manager.clear_meter()
	$"../Rotater/GrappleTransform/GrabHand".visible=false
	
	await delay(0.12)
	sc.set_base_stat("HitProcessor.immune",false)
	sc.set_base_stat("ContactDamager.enabled",true)
	sc.set_base_stat("Hitbox.collision_disabled",true)


func update_scale(value):
	fb_dmg=int(1)

func health_scale():
	return 1.0-(health_manager.health/100.0)
