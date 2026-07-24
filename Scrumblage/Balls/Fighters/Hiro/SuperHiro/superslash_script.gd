extends BehaviourScript
@onready var hit_processor = $"../HitProcessor"
@onready var sprite1 =  $"../Visual/Default/BSprite"
@onready var sprite2 = $"../Visual/Default/BSprite/SlashAfterImg"
var lv4 ## ★ This variable gets checked true if Hiro's LV4 when she uses the slash.
var level=1
signal connected
var fb_dmg=1
var element ## ★ Used as a way to add status effects to the slashes. I only did the 3 elemental ones like we discussed.

func _ready():
	super()
	if level==1:
		sc.set_base_stat("Ball.ball_scale",1.5)
		sc.set_base_stat("Hitbox.tick_wait",0.1)
	elif level==2:
		sc.set_base_stat("Ball.ball_scale",1.8)
		#sc.set_base_stat("Hitbox.tick_wait",0.085)
	elif level>=3 and level<99:
		sc.set_base_stat("Ball.ball_scale",2.1)
		#sc.set_base_stat("Hitbox.tick_wait",0.065)
	else:
		sc.set_base_stat("Ball.ball_scale",2.55)
		bounce_count=5
		sc.set_base_stat("Ball.velocity",1850)

	var el_id = randi_range(1,3) ## ★ Element Picker. Set up this way so each fired slash only deals ONE element per-lifetime.
	if el_id==1:
		element = "BURNING"
		sprite1.modulate=Color("ff5246")
	if el_id==2:
		element = "CHILLED"
		sprite1.modulate=Color("48a1d4")
	if el_id==3:
		element = "ELECTRO"
		sprite1.modulate=Color("a49b2e")

	#await delay(3)
	#delete()
	ball.bounce_wall.connect(bounced.unbind(1))
	
var bounce_count=3
func bounced():
	bounce_count-=1
	if bounce_count<=0:
		ball.set_wall_collide(false)


func hit_process(data):
	var fireball_meter:float=20
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var critted = data["CRIT"]
	var id = data["ID"]
	if attacker==ball and id=="Beam":
		if level>=99:
			StatusEffectManager.set_effect(ball.get_root_creator(),victim,"BURNING",fb_dmg,{"SOURCE":attacker})
			StatusEffectManager.set_effect(ball.get_root_creator(),victim,"CHILLED",fb_dmg,{"SOURCE":attacker})
			StatusEffectManager.set_effect(ball.get_root_creator(),victim,"ELECTRO",fb_dmg,{"SOURCE":attacker})
		else:
			StatusEffectManager.set_effect(ball.get_root_creator(),victim,element,fb_dmg,{"SOURCE":attacker})
		connected.emit(fireball_meter*victim.get_value_scale())
		

func colorswapper():
	if is_instance_valid(ball):
		var hue = fmod(Time.get_ticks_msec() / 300.0 * 0.25, 1.0)
		sprite1.modulate = Color.from_hsv(hue, 0.85, 1.0)

func delete():
	await get_tree().process_frame
	ball.queue_free()

func _physics_process(_delta):
	if HitstopManager.hitstopped:
		return
	if level>=99:
		colorswapper()
	#var dir = Global.dir_closest_ball(ball) ## ★ Ignore this, I was testing if it worked and he kept missing so fucking bad 😭
	#if dir == Vector2.ZERO:
	#	return
	#ball.set_velocity(dir*(ball.get_velocity().length()+65))
