extends StatusEffect
var baller:BallBodyBase=null
@onready var icecube = $Icecube


func set_target(ball,value):
	super(ball,value)
	counter=value
	baller=ball
	check_freeze()
	icecube.scale=Vector2(1,1)*baller.ball_scale

func update(value):
	if freezed:
		return
	counter +=value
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
		EventManager.hit.emit({"VICTIM":baller,"TYPE":"STATUS_EFFECT","DAMAGE":4,"HITSTOP_OVERRIDE":0.25,"SFX":"res://Sounds/lighter.wav",
		"ID":"STATUS_FREEZE"})
		freezed=true
		freeze()
		
func freeze():
	SoundQueue.play("res://Sounds/glass-break-pop_F_minor.wav")
	baller.stat_controller.add_modifier("ContactDamager.enabled",2,false,"FREEZED")
	baller.stat_controller.add_modifier("Hitbox.collision_disabled",2,true,"FREEZED")
	baller.stat_controller.add_modifier("BehaviourScript.behaviour_active",2,false,"FREEZED")
	baller.stat_controller.add_modifier("Rotater.bounce_spin_boost",1,0.1,"FREEZED")
	baller.stat_controller.add_modifier("Mood.disabled",2,true,"FREEZED")
	baller.stat_controller.add_modifier("Rotater.locked",2,true,"FREEZED")
	baller.stat_controller.add_modifier("Ball.velocity",1,0.1,"FREEZED")

func update_slow():
	baller.stat_controller.remove_modifier("FREEZE_SLOW")
	baller.stat_controller.add_modifier("Ball.velocity",1,1.0-(0.7*scaler()),"FREEZE_SLOW")

var lose_value=1.5
func _process(delta):
	if baller!=null and is_instance_valid(baller):
		icecube.global_position=baller.global_position
		
	update_slow()
	var mod_a=0.05+0.45*scaler()
	if freezed:
		mod_a*=2.0
	icecube.modulate.a=mod_a
	counter-=delta*lose_value
		
	if counter<=0.0:
		baller.stat_controller.remove_modifier("FREEZED")
		baller.stat_controller.remove_modifier("FREEZE_SLOW")
		queue_free()
		
func scaler():
	return min(1.0,counter/10.0)
