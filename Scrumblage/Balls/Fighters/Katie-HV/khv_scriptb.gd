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




@onready var lv = $"../StatsUI/BallStatDisplay/BattleBar/LV"
@onready var meter_manager = $"../MeterManager"
@onready var weapon_hitbox = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox"
@onready var rotater = $"../Rotater"

@onready var hit_processor = $"../HitProcessor"

#var f_res=load("res://Balls/Fighters/Hiro/Fireball.tscn")
#var counter:float=0.0
#var fb_dmg=4
func _ready():
	super()
	sc=ball.stat_controller
	weapon_hitbox.hit_weapon.connect(mid_gain)
	#$Looper.trigger.connect(fire_ball)
	
	$GainHurt.multiplier=0
	
signal hit

func _customhitfx(dealt_damage,hitstop_override):
	if is_instance_valid(closest_ball(ball)):
		var data_dict={"DAMAGE":dealt_damage,
			"ATTACKER":ball,
			"VICTIM":closest_ball(ball),}
		if hitstop_override !=-1:
			data_dict["HITSTOP_OVERRIDE"]=hitstop_override
			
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
	var victim = data["VICTIM"]
	var dmg = data["DAMAGE"]
	var _id = data["ID"]
	
	if attacker==ball:
		%Fx1.position = closest_ball(ball).position
		fx1pos = closest_ball(ball).position
		if _id == "Crusaber":
			swingex = -60
		if victim.is_in_group("AntiInteract"):
			return
		if is_instance_valid(closest_ball(ball)):
			if victim==closest_ball(ball) && !victim.is_in_group("AntiInteract"):
				if _id == "Crusaber":
					%sfxHit1.playing = true
					meter_manager.gain_meter(15)
					#if !hitcru:
						#hitcru = true
						#meter_manager.gain_meter(10)
						#playfx1 = 30
						#%sfxFlash.playing = true
						#_customhitfx(0,0.2)
				if _id == "Pandora":
					%sfxFlash2.playing = true
					%TCross2.emitting = true
					ultimatestack += randi_range(1,3)
			if meter_manager.meter >= 95:
				hitpan = true
				hitcru = true
	if victim==ball:
		swingex = -60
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
	sc.set_base_stat("Rotater.bounce_spin_boost",0)
	var pos = ball.position
	
	
	%Katiestack.text = "x" + str(1 + ultimatestack)
	if is_instance_valid(closest_ball(ball)):
		opos = closest_ball(ball).position
		if closest_ball(ball).name == "HongBall" && theduel == 200:
			hongball = closest_ball(ball)
			theduel = 199
	##FX
	if $"../Visuals/Default".texture == preload("res://Balls/Fighters/Katie-HV/KatieballC.png"):
		%SkillAura.emitting = true
	else:
		%SkillAura.emitting = false
	if !HitstopManager.hitstopped:
		#ultimate
		meter_manager.gain_meter(0.02)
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
				$"../Visuals/Default".texture = preload("res://Balls/Fighters/Katie-HV/KatieballC.png")
		hasiframe -= 1
		if hasiframe == 0:
			sc.set_base_stat("HitProcessor.immune",false)
		if hitcru && hitpan && ultimate <= 0: 
			sc.set_base_stat("HitProcessor.hitstun",0.0)
			sc.set_base_stat("HitProcessor.critstop",0.1)
			ultimate = 120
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
					%sfxFlash.playing = true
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
						if ultimate % 6 == 0:
							_customhitfx(1,0.04)
							%sfxHit1.playing = true
							%FxStab.texture = preload("res://Balls/Fighters/Katie-HV/Katieballw3ex1.png")
						if ultimate % 6 == 3:
							_customhitfx(1,0.04)
							%sfxHit1.playing = true
							%FxStab.texture = preload("res://Balls/Fighters/Katie-HV/Katieballw3ex2.png")
						if ultimate == 55:
							%FxStab.texture = preload("res://Balls/Fighters/Katie-HV/Katieballw3.png")
					if ultimate == 50:
						ultimatestack -= 1
						ultimate = 71
				if ultimatevar % 3 == 1:
					%FxStab.rotation_degrees = 90
					if getside == -1:
						%FxStab.scale = Vector2(1.0,-1.0)
					else:
						%FxStab.scale = Vector2(1.0,1.0)
					if ultimate < 65 && ultimate >= 55:
						ball.position = Vector2( (pos.x*4 + opos.x)/5, (pos.y*4 + opos.y)/5 )
						if ultimate % 6 == 0:
							_customhitfx(1,0.07)
							%sfxHit1.playing = true
							%FxStab.texture = preload("res://Balls/Fighters/Katie-HV/Katieballw4.png")
						if ultimate % 6 == 3:
							_customhitfx(1,0.07)
							%sfxHit1.playing = true
							%FxStab.texture = preload("res://Balls/Fighters/Katie-HV/Katieballw4ex.png")
						if ultimate == 55:
							%FxStab.texture = preload("res://Balls/Fighters/Katie-HV/Katieballw4.png")
					if ultimate == 50:
						ultimatestack -= 1
						ultimate = 71
				if ultimatevar % 3 == 2:
					if getside == -1:
						%FxStab.scale = Vector2(0.7,-0.7)
					else:
						%FxStab.scale = Vector2(0.7,0.7)
					if ultimate > 60 && ultimate < 70:
						%FxStab.rotation_degrees += 35
						ball.position = Vector2( (pos.x*3 - 250*getside + opos.x)/4, (pos.y*5 + opos.y)/6 )
					if ultimate == 60:
						if pos.x > opos.x:
							getside = -1
						else:
							getside = 1
						%FxStab.rotation_degrees = 90
						_customhitfx(3,0.2)
						%sfxHit2.playing = true
						%FxStab.texture = preload("res://Balls/Fighters/Katie-HV/Katieballw5ex.png")
					if ultimate == 55:
						%FxStab.texture = preload("res://Balls/Fighters/Katie-HV/Katieballw5.png")
					if ultimate == 50:
						ultimatestack -= 1
						ultimate = 71
			if ultimatestack <= 0:
				if ultimate > 55:
					%FxStab.rotation_degrees = degree + 270
				if ultimate == 70:
					EventManager.shake.emit(0.5)
					sc.set_base_stat("HitProcessor.immune",true)
					hasiframe = 20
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
				if ultimate >= 50 && ultimate < 60:
					%FxStab.texture = preload("res://Balls/Fighters/Katie-HV/Katieballwex2.png")
					ball.position = Vector2( (pos.x*5 + getside*60 + opos.x)/6, (pos.y*5 + opos.y)/6 )
					if ultimate == 55:
						%TFlash2.emitting = true
						_customhitfx2(8,0.1)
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
					%sfxSuper.playing = true
					$"../Rotater".scale = Vector2(1,1)
					$"../Visuals/Default".texture = preload("res://Balls/Fighters/Katie-HV/KatieballA.png")
					$"../Visuals/Hurt".texture = preload("res://Balls/Fighters/Katie-HV/KatieballB.png")
					%TCross.emitting = true
					hitpan = false
					hitcru = false
			if ultimate > 80:
				$"../Visuals/Default".offset = Vector2(randi_range(-16,16),randi_range(-16,16))
				if ultimate > 100:
					$"../Rotater".scale.x -= 0.05
					$"../Rotater".scale.y -= 0.05
				if ultimate % 10 > 5:
					ball.modulate = Color("ffffff")
					$"../Visuals/Default".texture = preload("res://Balls/Fighters/Katie-HV/KatieballA.png")
				else:
					ball.modulate = Color("ff0062")
					$"../Visuals/Default".texture = preload("res://Balls/Fighters/Katie-HV/KatieballB.png")
				meter_manager.gain_meter(-5)
			if ultimate == 80:
				$"../Visuals/Default".offset = Vector2(0,0)
				_customhitfx(0,0.2)
				ball.modulate = Color("ffffff")
				$"../Rotater".scale = Vector2(0,0)
				$"../Visuals/Default".texture = preload("res://Balls/Fighters/Katie-HV/KatieballC.png")
				$"../Visuals/Hurt".texture = preload("res://Balls/Fighters/Katie-HV/KatieballC.png")
				%sfxEn.playing = true
				%TFlash.emitting = true
				sc.set_base_stat("HitProcessor.immune",true)
				hasiframe = 20 + ultimatestack*10
			ultimate -= 1
		#extendswing
		if swingex < 0:
			swingex += 1
			sc.set_base_stat("Rotater.rotation_rate",14)
			if swingex == -50 or swingex == -70:
				%Weapon.visible = false
				%Swinger.visible = true
		else:
			sc.set_base_stat("Rotater.rotation_rate",3)
			%Weapon.visible = true
			%Swinger.visible = false
		
		
	
	if meter_manager.is_full():
		pass



func mid_gain(area):
	pass
	
		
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
