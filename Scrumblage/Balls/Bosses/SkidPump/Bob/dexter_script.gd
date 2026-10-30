extends BehaviourScript
var state:String = "BASIC":
	set(val):
		state =val
		%AfterImager.active=state=="STALK"
		#$"../Rotater".visible=state=="BASIC"
		%SharpenAnim.visible=state=="SHARPEN"
		%StabAttack.visible=state=="STABBING"
		if state=="STALK":
			$"../Visuals/Default".set_visual("Stalk")
		if state=="STABBING":
			$"../Visuals/Default".set_visual("Crazy")
		if state=="BASIC":
			$"../Visuals/Default".set_visual("Default")
		sc.set_base_stat("HitProcessor.immune",state=="STABBING")
		sc.set_base_stat("ContactDamager.enabled",state=="STALK")
		sc.set_base_stat("Ball.velocity",0 if state=="STALK" else 320)
		%Mood.disabled = state!="BASIC"
		#sc.set_base_stat("Hitbox.active",state=="BASIC")


func _ready():
	super()
	%Looper.trigger.connect(stab_mode)
	state="BASIC"
	
	
var stab_target:BallBodyBase=null:
	set(val):
		var pre_val=stab_target
		if pre_val!=null and pre_val!=val:
			pre_val.knocked_down.disconnect(clear_target)
		stab_target=val
		if stab_target!=null:
			stab_target.knocked_down.connect(clear_target)

func clear_target():
	stab_target=null
	stab_count_max=1
	stabstate_end()
	

func stab_mode():
	if state!="BASIC":return
	var rand = randf()
	var chance = lerpf(0.2,0.95,pow(clampf(stab_count_max/8,0,1),0.7))
	if stab_target==null:
		stab_target = Global.closest_ball(ball)
	if rand>chance or stab_target==null:
		state="SHARPEN"
		%SharpPlayer.play("sharpen")
		SoundQueue.play("res://Balls/Bosses/SkidPump/Bob/Sharpen.wav",1,2.5)
		await %SharpPlayer.animation_finished
		stab_count_max*=2
		state="BASIC"
	
	else:
		SoundQueue.play("res://Balls/Bosses/SkidPump/Bob/dubstep-violin-shot.wav")
		%HealthManager.set_overhealth(max(stab_count_max*5,10))
		stalk_duration=max_stalk_duration
		EventManager.special_move(ball,null,"")
		state="STALK"
		ball.set_velocity(ball.get_velocity().normalized())

func hit_process(data:Dictionary):
	if data.VICTIM==ball:
		stalk_duration-=data.DAMAGE/2.0
	
	if !state=="STALK":return
	if !data.ATTACKER==ball or !data.ID=="STALK_HIT": return
	if data["VICTIM"]!=stab_target:return
	if data["VICTIM"].is_in_group("AntiGrapple") or data["VICTIM"].is_in_group("AntiInteract"):return
	stab_grab(data["ATTACKER"])
	
var grapple_status
func stab_grab(_ball):
	#%HealthManager.set_overhealth(0)
	curr_stab_count=stab_count_max
	grapple_status = StatusEffectManager.set_effect(ball,stab_target,"GRAPPLED",1,{"GRAPPLER":ball})
	%RemoteTransform2D.remote_path = stab_target.get_path()
	state="STABBING"
	%StabAnim.play("Stab")
	
var stab_count_max=1:
	set(val):
		stab_count_max=val
		%StabCount.text = str(val)
var curr_stab_count=stab_count_max

func stab_damage():
	var data_dict={"DAMAGE":5,
		"ATTACKER":ball,
		"VICTIM":stab_target,
		"CRIT_CHANCE":1,
		"CRIT_MULTIPLIER":1,
		"HITSTOP_SCALE":0.5}
	EventManager.hit.emit(data_dict)
	
func stab_end():
	curr_stab_count-=1
	stab_count_max-=1
	if curr_stab_count>0 and stab_target!=null:
		%StabAnim.play("Stab")
	else:
		stabstate_end()

func stabstate_end():
		%RemoteTransform2D.remote_path = NodePath()
		if grapple_status:
			grapple_status.clear_grapple()
		state="BASIC"
		stab_target=null
		stab_count_max=1
	
var max_stalk_duration=8
var stalk_duration=0
func _physics_process(delta: float) -> void:
	
	%DeathMark.visible = stab_target!=null
	if stab_target:
		%DeathMark.global_position = stab_target.global_position
	if HitstopManager.hitstopped:return
	
	
	%StabAnim.speed_scale = 1 + (stab_count_max/4.0)
	
	if state=="STALK" and stab_target!=null:
		
		stalk_duration+=delta
		var dir = ball.global_position.direction_to(stab_target.global_position)
		var target_angle = dir.angle()
		%StabAttack.rotation = target_angle
		ball.add_velocity(dir*(15+stalk_duration*2.5))
		if %HealthManager.overhealth<=0:
			stabstate_end()
			return
	
