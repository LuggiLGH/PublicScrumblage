extends BehaviourScript

var level = 1
var swingex = 0
var hitcru = false
var hitpan = false
var fx1pos = Vector2()

var ultimate = 0
var ultimatestack = 0
var ultimaterepeat = 0
var ultimatevar = 0
var getside = 0

var opos = Vector2()
var pos = Vector2()
var hasiframe = 0

var theduel = 200

var dodged = 0
var bulletstorm = 0
@onready var default: Node2D = $"../Visuals/Default"

@onready var lv = $"../StatsUI/BallStatDisplay/BattleBar/LV"
@onready var meter_manager = $"../MeterManager"
@onready var weapon_hitbox = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox"
@onready var rotater = $"../Rotater"
@onready var after_imager: Node = $AfterImager

@onready var hit_processor = $"../HitProcessor"

#var f_res=load("res://Balls/Fighters/Hiro/Fireball.tscn")
#var counter:float=0.0
#var fb_dmg=4
func _ready():
	super()
	weapon_hitbox.hit_weapon.connect(mid_gain)
	#$Looper.trigger.connect(fire_ball)
	ball.dodged.connect(weaved)
	$GainHurt.multiplier=0

func update_skin():
	
	if Global.skin_mode == "Summer":
		$"../StatsUI/BallStatDisplay/WinSpeech/WinBubble/Description".text = "Who are you people, what are doing near my grill, please leave immediately-"

		replace_texture_recursive(
			get_tree().current_scene,
			preload("res://Balls/Fighters/Katie-HV/KatieballshellA.png"),
			preload("res://Balls/Fighters/Katie-HV/SummerSkin/KatieballshellA.png")
		)
		replace_texture_recursive(
			get_tree().current_scene,
			preload("res://Balls/Fighters/Katie-HV/Katieballw1.png"),
			preload("res://Balls/Fighters/Katie-HV/SummerSkin/Katieballw1.png")
		)
		replace_texture_recursive(
			get_tree().current_scene,
			preload("res://Balls/Fighters/Katie-HV/Katieballw1ex.png"),
			preload("res://Balls/Fighters/Katie-HV/SummerSkin/Katieballw1ex.png")
		)
		replace_texture_recursive(
			get_tree().current_scene,
			preload("res://Balls/Fighters/Katie-HV/Katieballw2.png"),
			preload("res://Balls/Fighters/Katie-HV/SummerSkin/Katieballw2.png")
		)
		replace_texture_recursive(
			get_tree().current_scene,
			preload("res://Balls/Fighters/Katie-HV/Katieballw2ex.png"),
			preload("res://Balls/Fighters/Katie-HV/SummerSkin/Katieballw2ex.png")
		)
		replace_texture_recursive(
			get_tree().current_scene,
			preload("res://Balls/Fighters/Katie-HV/Katieballw3.png"),
			preload("res://Balls/Fighters/Katie-HV/SummerSkin/Katieballw3.png")
		)
		replace_texture_recursive(
			get_tree().current_scene,
			preload("res://Balls/Fighters/Katie-HV/Katieballw3-sheet.png"),
			preload("res://Balls/Fighters/Katie-HV/SummerSkin/Katieballw3-sheet.png")
		)
		replace_texture_recursive(
			get_tree().current_scene,
			preload("res://Balls/Fighters/Katie-HV/Katieballw3ex1.png"),
			preload("res://Balls/Fighters/Katie-HV/SummerSkin/Katieballw3ex1.png")
		)

		replace_texture_recursive(
			get_tree().current_scene,
			preload("res://Balls/Fighters/Katie-HV/Katieballw3ex2.png"),
			preload("res://Balls/Fighters/Katie-HV/SummerSkin/Katieballw3ex2.png")
		)

		replace_texture_recursive(
			get_tree().current_scene,
			preload("res://Balls/Fighters/Katie-HV/Katieballw3ex2b-sheet.png"),
			preload("res://Balls/Fighters/Katie-HV/SummerSkin/Katieballw3ex2b-sheet.png")
		)
		replace_texture_recursive(
			get_tree().current_scene,
			preload("res://Balls/Fighters/Katie-HV/Katieballw4.png"),
			preload("res://Balls/Fighters/Katie-HV/SummerSkin/Katieballw4.png")
		)
		replace_texture_recursive(
			get_tree().current_scene,
			preload("res://Balls/Fighters/Katie-HV/Katieballw4ex.png"),
			preload("res://Balls/Fighters/Katie-HV/SummerSkin/Katieballw4ex.png")
		)
		replace_texture_recursive(
			get_tree().current_scene,
			preload("res://Balls/Fighters/Katie-HV/Katieballw5.png"),
			preload("res://Balls/Fighters/Katie-HV/SummerSkin/Katieballw5.png")
		)
		replace_texture_recursive(
			get_tree().current_scene,
			preload("res://Balls/Fighters/Katie-HV/Katieballw5ex.png"),
			preload("res://Balls/Fighters/Katie-HV/SummerSkin/Katieballw5ex.png")
		)
		replace_texture_recursive(
			get_tree().current_scene,
			preload("res://Balls/Fighters/Katie-HV/Katieballwex2.png"),
			preload("res://Balls/Fighters/Katie-HV/SummerSkin/Katieballwex2.png")
		)
	
signal hit

func _customhitfx(dealt_damage,hitstop_override):
	if is_instance_valid(closest_ball(ball)):
		var data_dict={"DAMAGE":dealt_damage,
			"ATTACKER":ball,
			"VICTIM":closest_ball(ball),}
		if hitstop_override !=-1:
			data_dict["HITSTOP_SCALE"]=hitstop_override
			
		EventManager.hit.emit(data_dict)
		
		hit.emit()
	
func _customhitfx2(dealt_damage,hitstop_override):
	if is_instance_valid(closest_ball(ball)):
		var data_dict={"DAMAGE":dealt_damage,
			"ATTACKER":ball,
			"VICTIM":closest_ball(ball),
			"KNOCKBACK": 120.0,
			"DIRECTION": ball.get_velocity(),
			"SELF_KNOCKBACK": 0.0,
			"CRIT_CHANCE":1.0,
			"CRIT_MULTIPLIER":1.0,}
		if hitstop_override !=-1:
			data_dict["HITSTOP_OVERRIDE"]=hitstop_override
			
		EventManager.hit.emit(data_dict)
		
		hit.emit()
	
func hit_process(data):
	var attacker=data["ATTACKER"]
	var victim :BallBodyBase= data["VICTIM"]
	var dmg = data["DAMAGE"]
	var _id = data["ID"]
	
	if attacker==ball:
		if _id == "Bullet":
			%sfxHit3.playing = true
		if _id == "Pandora":
			%sfxFlash2.playing = true
			%TCross2.emitting = true
			ultimatestack += 1 * victim.get_value_scale()
			swingex = -65 * victim.get_value_scale()
			
		%Fx1.position = closest_ball(ball).position
		fx1pos = closest_ball(ball).position
		#if dmg == 4:
			#swingex = -60
		if victim.is_in_group("AntiInteract"):
			return
		if is_instance_valid(closest_ball(ball)):
			if victim==closest_ball(ball) && !victim.is_in_group("AntiInteract"):
				if _id == "Crusaber":
					%sfxHit1.playing = true
					#meter_manager.gain_meter(10)
					#if !hitcru:
						#hitcru = true
						#meter_manager.gain_meter(10)
						#playfx1 = 30
						#%sfxFlash.playing = true
						#_customhitfx(0,0.2)
				
	#if victim==ball:
		#swingex = -60
		#StatusEffectManager.set_effect(victim,"BURNING",1,{"SOURCE":ball})
		#StatusEffectManager.set_effect(victim,"FREEZE",3)
		#StatusEffectManager.set_effect(victim,"TOXIC",3)
		#StatusEffectManager.set_effect(victim,"ELECTRO",2)
		#StatusEffectManager.set_effect(victim,"HEALING",3)
		#StatusEffectManager.set_effect(victim,"SLEEPING",2)
		#StatusEffectManager.set_effect(victim,"BRITTLE",20)
	
	
#func level_scaler()->float:
	#var scale=1.0
	#if level!=3:
		#scale=pow(float(3-level)/3.0,1.3)
		#
	#return scale
var hongball = null

func _physics_process(delta):
	
	%Katiestack.text = "x" + str(1 + floor(ultimatestack*10)/10.0)
	
	
	if dodged > 0:
		dodged -= 1
		if dodged > 20:
			ball.position += ball.get_velocity()/45.0
		ball.position += ball.get_velocity()/125.0
	
	if (meter_manager.meter >= 90 && hitcru == false):
		hitpan = true
		hitcru = true

	#sc.set_base_stat("Rotater.bounce_spin_boost",0)
	var pos = ball.position 
	
	var current_hp = $"../StatsUI/BallStatDisplay/BattleBar/Healthbar/Healthbar".value
	
	#var angle1 = $"../Rotater2".rotation_degrees*-1 - 45
	#var angle2 = $"../Rotater2".rotation_degrees*-1 - 45
	#%Bgun.angle_min = angle1 - 6.0
	#%Bgun.angle_max = angle1 + 6.0
	#%Bgun2.angle_min = angle1 - 6.0
	#%Bgun2.angle_max = angle1 + 6.0
	#
	#%Rgun.angle_min = angle2 - 6.0
	#%Rgun.angle_max = angle2 + 6.0
	#%Rgun2.angle_min = angle2 - 6.0
	#%Rgun2.angle_max = angle2 + 6.0
	
	$"../Visuals/AnimationPlayer".hurt_switch=ultimate<=0
	
	if is_instance_valid(closest_ball(ball)):
		opos = closest_ball(ball).position
		if closest_ball(ball).name == "HongBall" && theduel == 200:
			hongball = closest_ball(ball)
			theduel = 199
	##FX
	if $"../Visuals/Default/Combo".visible:
		%SkillAura.emitting = true
	else:
		%SkillAura.emitting = false
		
		
	if !HitstopManager.hitstopped:
		#ultimate
		if bulletstorm > 0:
			if bulletstorm % 12 == 0:
				%sfxHit1.playing = true
			if bulletstorm % 12 == 6:
				%sfxHit1.playing = true
			if bulletstorm == 60:
				%KShell1.emitting = true
				bulletstorm = 30
				$"../Rotater2".visible = true
				sc.set_base_stat("HitboxBullet.active",true)
			if bulletstorm == 1:
				$"../Rotater2".visible = false
				sc.set_base_stat("HitboxBullet.active",false)
			bulletstorm -= 1
		if ultimate <= 0:
			meter_manager.gain_meter(0.05 + 1.75*(ultimatestack/100.0 )+ 0.1*(1.0-(current_hp/100.0)) )
		if hitcru:
			sc.set_base_stat("Hitbox.active",false)
			if $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox".scale.x > 0.0:
				$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox".scale.x -= 0.025
				$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox".scale.y -= 0.025
			else:
				$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox".visible = false
			sc.set_base_stat("HitFlipper.damage",0.0)
		else:
			sc.set_base_stat("Hitbox.active",true)
			if $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox".scale.x < 1.0:
				$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox".visible = true
				$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox".scale.x = 1.0
				$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox".scale.y = 1.0
			sc.set_base_stat("HitFlipper.damage",4.0)
			
		if hitpan:
			sc.set_base_stat("Hitbox2.active",false)
			if $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox2".scale.x > 0.0:
				$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox2".scale.x -= 0.025
				$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox2".scale.y -= 0.025
			else:
				$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox2".visible = false
			sc.set_base_stat("HitFlipper2.damage",0.0)
		else:
			$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox2".monitoring = true
			if $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox2".scale.x < 1.0:
				$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox2".visible = true
				$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox2".scale.x = 1.0
				$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox2".scale.y = 1.0
			sc.set_base_stat("Hitbox2.active",true)
		
		if theduel < 200 && is_instance_valid(hongball):
			theduel -= 1
			StatusEffectManager.set_effect(hongball,"COMBO",2000)
			if theduel < 120 && abs(theduel)%40 == 0 && ultimate <= 0 && ultimatestack < 6:
				ultimatestack += 1
			if ultimate <= 0:
				meter_manager.gain_meter(0.06)
			if theduel == 180:
				hitpan = true
				hitcru = true
			if theduel == 140:
				$"../StatsUI/BallStatDisplay/WinSpeech/WinBubble/Description".text = "Even a Devil may cry."
				EventManager.special_move(ball,load("res://Balls/Fighters/Katie-HV/DAEMON_INSTALL.png"),"res://Sounds/roblox-game-type-rocket-sound-fx_A#_minor.wav")
				%sfxEn2.playing = true
				EventManager.shake.emit(0.4)
				ultimatestack = 4
			if theduel < 120:
				default.set_visual("Combo")
		hasiframe -= 1
		if hasiframe == 0:
			sc.set_base_stat("HitProcessor.immune",false)
		if hitcru && hitpan && ultimate <= 0: 
			sc.set_base_stat("HitProcessor.hitstun",0.0)
			sc.set_base_stat("HitProcessor.critstop",0.1)
			ultimate = 180
			%Suitcase1.emitting = true
			%TCross.emitting = true
			%sfxEnPrep.playing = true
			
		if ultimate > 0:
			var degree = rad_to_deg(opos.angle_to_point(pos))
			swingex = 0
			if ultimatestack > 0:
				if ultimate == 70:
					EventManager.shake.emit(0.2)
					ultimatevar += randi_range(1,2)
					print(ultimatevar)
					%TCross.emitting = true
					%TFlashS.emitting = true
					%sfxSwap.playing = true
					%FxStab.visible = true
					%FxStab.scale = Vector2(0.7,0.7)
					if pos.x > opos.x:
						getside = -1
					else:
						getside = 1
					if ultimatevar % 3 == 0:
						%FxStab.offset = Vector2(0,-100.0)
						%FxStab.texture = preload("res://Balls/Fighters/Katie-HV/Katieballw3.png")
					if ultimatevar % 3 == 1:
						%sfxEnPrep2.playing = true
						%FxStab.offset = Vector2(80.0,-40.0)
						%FxStab.texture = preload("res://Balls/Fighters/Katie-HV/Katieballw4.png")
					if ultimatevar % 3 == 2:
						%FxStab.offset = Vector2(0,-120.0)
						%FxStab.texture = preload("res://Balls/Fighters/Katie-HV/Katieballw5.png")
				if ultimatevar % 3 == 0:
					if ultimate > 55:
						%FxStab.rotation_degrees = degree + 270
					if ultimate < 65 && ultimate >= 55:
						ball.position = Vector2( (pos.x*3 - 400*getside + opos.x)/4, pos.y )
						%FxStab.rotation_degrees = degree + 270
						if ultimate == 64:
							%KShell1.emitting = true
						if ultimate == 55:
							_customhitfx(3,0.01)
							StatusEffectManager.set_effect(ball,"INSTAHEAL",1)
						if ultimate % 6 == 0:
							HitstopManager.set_histop(0.05)
							%sfxHit1.playing = true
							%FxStab.texture = preload("res://Balls/Fighters/Katie-HV/Katieballw3ex1.png")
						if ultimate % 6 == 3:
							HitstopManager.set_histop(0.05)
							%sfxHit1.playing = true
							%FxStab.texture = preload("res://Balls/Fighters/Katie-HV/Katieballw3ex2.png")
						if ultimate == 55:
							%FxStab.texture = preload("res://Balls/Fighters/Katie-HV/Katieballw3.png")
					if ultimate == 54:
						%FxStab.texture = null
						ultimatestack -= 1
						ultimate = 71
				if ultimatevar % 3 == 1:
					%FxStab.rotation_degrees = 90
					if getside == -1:
						%FxStab.scale = Vector2(1.0,-1.0)
					else:
						%FxStab.scale = Vector2(1.0,1.0)
					if ultimate < 65 && ultimate >= 55:
						ball.position = Vector2( (pos.x*3 + opos.x)/4, (pos.y*3 + opos.y)/4 )
						if ultimate == 55:
							_customhitfx(3,0.01)
							StatusEffectManager.set_effect(ball,"INSTAHEAL",1)
						if ultimate % 4 == 0:
							HitstopManager.set_histop(0.05)
							%sfxHit1.playing = true
							%FxStab.texture = preload("res://Balls/Fighters/Katie-HV/Katieballw4.png")
						if ultimate % 4 == 2:
							HitstopManager.set_histop(0.05)
							%sfxHit1.playing = true
							%FxStab.texture = preload("res://Balls/Fighters/Katie-HV/Katieballw4ex.png")
						if ultimate == 55:
							%FxStab.texture = preload("res://Balls/Fighters/Katie-HV/Katieballw4.png")
					if ultimate == 50:
						%FxStab.texture = null
						ultimatestack -= 1
						ultimate = 71
				if ultimatevar % 3 == 2:
					if pos.x > opos.x:
						getside = -1
					else:
						getside = 1
					if getside == -1:
						%FxStab.scale = Vector2(0.7,-0.7)
					else:
						%FxStab.scale = Vector2(0.7,0.7)
					if ultimate >= 60 && ultimate < 70:
						#ball.position = Vector2( (pos.x*3 - 400*getside + opos.x)/4, pos.y )
						%FxStab.rotation_degrees = ((degree - (ultimate - 60)*25 + 90)) + 180*int(getside == 1)
						#ball.position = Vector2( (pos.x*3 - 250*getside + opos.x)/4, (pos.y*5 + opos.y)/6 )
					if ultimate == 60:
						%FxStab.rotation_degrees = ((degree + 90)) + 180*int(getside == 1)
						_customhitfx(3,0.1)
						StatusEffectManager.set_effect(ball,"INSTAHEAL",1)
						HitstopManager.set_histop(0.15)
						%sfxHit2.playing = true
						%FxStab.texture = preload("res://Balls/Fighters/Katie-HV/Katieballw5ex.png")
					if ultimate == 58:
						%KShell2.emitting = true
						%FxStab.texture = preload("res://Balls/Fighters/Katie-HV/Katieballw5.png")
					if ultimate == 50:
						%FxStab.texture = null
						ultimatestack -= 1
						ultimate = 71
			if ultimatestack <= 0:
				if ultimate > 55:
					%FxStab.rotation_degrees = degree + 270
				if ultimate == 70:
					EventManager.shake.emit(0.5)
					sc.set_base_stat("HitProcessor.immune",true)
					hasiframe = 30
					if pos.x > opos.x:
						getside = -1
					else:
						getside = 1
					%TCross.emitting = true
					%FxStab.offset = Vector2(0,-200.0)
					%sfxFlash.playing = true
					%FxStab.visible = true
					%FxStab.scale = Vector2(0.7,0.7)
					%FxStab.texture = preload("res://Balls/Fighters/Katie-HV/Katieballw2.png")
					sc.set_base_stat("Ball.dodge_rate",0.0)
				if ultimate >= 50 && ultimate < 60:
					%FxStab.texture = preload("res://Balls/Fighters/Katie-HV/Katieballwex2.png")
					ball.position = Vector2( (pos.x*5 + getside*60 + opos.x)/6, (pos.y*5 + opos.y)/6 )
					if ultimate == 55:
						%TFlash2.emitting = true
						_customhitfx2(6,0.1)
						StatusEffectManager.set_effect(ball,"INSTAHEAL",4)
						%sfxHit2.playing = true
						ultimate = 50
				if ultimate < 50 && ultimate > 30:
					if is_instance_valid(closest_ball(ball)):
						if pos.x > opos.x:
							closest_ball(ball).position.x -= 40
							ball.position.x += 20
						else:
							closest_ball(ball).position.x += 40
							ball.position.x -= 20
					%FxStab.scale.x -= 0.02
					%FxStab.scale.y -= 0.02
					if ultimate % 6 <= 2:
						%FxStab.visible = false
					else:
						%FxStab.visible = true
				if ultimate < 20 && ultimate > 1:
					$"../Rotater".scale.x += 0.05
					$"../Rotater".scale.y += 0.05
				if ultimate == 30:
					%FxStab.visible = false
				if ultimate == 1:
					sc.set_base_stat("HitProcessor.hitstun",0.15)
					sc.set_base_stat("HitProcessor.critstop",0.45)
					ultimatestack = 0
					$"../Rotater".scale = Vector2(1,1)
					hitpan = false
					hitcru = false
					%TCross.emitting = true
					default.set_visual("Default")
					%sfxSuper.playing = true
				if ultimate == 40:
					bulletstorm = 60
			if ultimate > 80+60:
				ball.position -= ball.get_velocity()/90.0
				$"../Visuals/Default/Default".offset = Vector2(randi_range(-16,16),randi_range(-16,16))
				if ultimate > 100:
					$"../Rotater".scale.x -= 0.05
					$"../Rotater".scale.y -= 0.05
				if ultimate % 10 > 5:
					ball.modulate = Color("ffffff")
					default.set_visual("Default")
				else:
					ball.modulate = Color("ff0062")
					default.set_visual("PU")
				meter_manager.gain_meter(-5)
			if ultimate == 80+60:
				$"../Visuals/Default/Default".offset = Vector2(0,0)
				ball.modulate = Color("ffffff")
				$"../Rotater".scale = Vector2(0,0)
				default.set_visual("Combo")
				%sfxEn.playing = true
				%TFlash.emitting = true
				%Suitcase2.emitting = true
				bulletstorm = 60
				ultimate -= 30
				sc.set_base_stat("Ball.dodge_rate",1)
			ultimate -= 1
		#extendswing
		
		if swingex < 0:
			swingex += 1
			after_imager.active=true
			sc.set_base_stat("Ball.mass",3)
			sc.set_base_stat("HitProcessor.knockback_scale",0.2)
			sc.set_base_stat("ClashBouncer.ignore_clash",true)
			sc.set_base_stat("ClashBouncer2.ignore_clash",true)
			sc.set_base_stat("Ball.velocity",380 + 500*(clampf(abs(swingex)/50.0,0.0,1.0)))
			sc.set_base_stat("Rotater.rotation_rate",13)
			sc.set_base_stat("Hitbox.tick_wait",0.2)
			
			%Weapon.visible = false
			%Swinger.visible = true
			
			$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Swinger/Swinger3".visible= rotater.get_a_velocity(true)>11.5
			$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Swinger/Swinger2".visible= rotater.get_a_velocity(true)>10
			$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Swinger/Swinger2".visible= rotater.get_a_velocity(true)>8
					
		else:
			sc.set_base_stat("Hitbox.tick_wait",0.4)
			sc.set_base_stat("HitProcessor.knockback_scale",1)
			after_imager.active=false
			sc.set_base_stat("Ball.mass",1)
			sc.set_base_stat("ClashBouncer.ignore_clash",false)
			sc.set_base_stat("ClashBouncer2.ignore_clash",false)
			sc.set_base_stat("Rotater.rotation_rate",1)
			%Weapon.visible = true
			%Swinger.visible = false
			sc.set_base_stat("Ball.velocity",380)
		
		
	
	if meter_manager.is_full():
		pass

func mid_gain(area):
	pass
	
		
func weaved():
	if randi_range(0,10) % 4 <= 2:
		%sfxFlash.playing = true
		%sfxSuper.playing = true
	if dodged <= 0:
		$"../DodgedFX".emitting = true
		dodged = 30
		
func closest_ball(ball):
	if get_tree()==null:
		return Vector2.ZERO
	var group = get_tree().get_nodes_in_group("Main").duplicate()
	group.erase(ball)

	if group.is_empty():
		return Vector2.ZERO
	var closest = null
	var closest_dist = INF

	for b:BallBodyBase in group:
		if b.team == ball.team or b.is_in_group("Invisible")or b.is_in_group("Petrified") or b.enabled==false:
			continue

		var d = ball.global_position.distance_to(b.global_position)
		if d < closest_dist:
			closest_dist = d
			closest = b
	return closest
	
func popup_effect():
	return
