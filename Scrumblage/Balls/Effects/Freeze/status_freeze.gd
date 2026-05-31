extends StatusEffect

@onready var icecube = $Icecube


func set_target(ball,value,data):
	super(ball,value,data)
	set_counter(value)
	baller=ball
	check_freeze()
	icecube.scale=Vector2(1,1)*baller.ball_scale



func update(value,data):
	if freezed:
		return
	set_counter(counter+value)
	check_freeze()
	return self
	

func check_apply(ball)->bool:
	
	if !super(ball):
		return false
	if ball.is_in_group("AntiFreeze"):
		return false
	return true

var freezed=false
func check_freeze():
	if counter>10 and freezed==false:
		EventManager.hit.emit({"VICTIM":baller,"TYPE":["STATUS_EFFECT"],"DAMAGE":3,"HITSTOP_SCALE":0.25,"SFX":"res://Sounds/lighter.wav",
		"ID":"STATUS_FREEZE"})
		freezed=true
		freeze()
		
func freeze():
	baller.stat_controller.remove_modifier("FREEZE_SLOW")
	SoundQueue.play("res://Sounds/glass-break-pop_F_minor.wav")
	baller.stat_controller.add_modifier("ContactDamager.enabled",2,false,"FREEZED")
	baller.stat_controller.add_modifier("Hitbox.collision_disabled",2,true,"FREEZED")
	baller.stat_controller.add_modifier("BehaviourScript.behaviour_active",2,false,"FREEZED")
	baller.stat_controller.add_modifier("Rotater.bounce_spin_boost",1,0.1,"FREEZED")
	baller.stat_controller.add_modifier("Mood.disabled",2,true,"FREEZED")
	baller.stat_controller.add_modifier("Rotater.locked",2,true,"FREEZED")
	baller.stat_controller.add_modifier("Ball.velocity",1,0.1,"FREEZED")
	baller.stat_controller.add_modifier("Ball.dodge_rate",1,0.0,"FREEZED")
	baller.stat_controller.add_modifier("Ball.bounce_speed_boost",1,0.1,"FREEZED")

	baller.stat_controller.add_modifier("Ball.dodge_rate",2,0,"FREEZED")
func update_slow():
	baller.stat_controller.remove_modifier("FREEZE_SLOW")
	baller.stat_controller.add_modifier("Ball.velocity",1,1.0-(0.7*scaler()),"FREEZE_SLOW")

var lose_value=1
func _process(delta):
	if baller!=null and is_instance_valid(baller):
		icecube.global_position=baller.global_position
		
	update_slow()
	var mod_a=0.05+0.45*scaler()
	if freezed:
		mod_a*=2.0
		set_counter(counter-delta*lose_value)
		
	icecube.modulate.a=mod_a
	
	set_counter(counter-delta*lose_value)
		
	if counter<=0.0:
		queue_free()

func on_leave():
	super()
	if is_instance_valid(baller)==false:
		return
	baller.stat_controller.remove_modifier("FREEZED")
	baller.stat_controller.remove_modifier("FREEZE_SLOW")
	
		
func scaler():
	return min(1.0,counter/10.0)
