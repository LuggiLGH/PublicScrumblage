extends BehaviourScript

var level = 1
var swingex = 0
var hitcru = false
var hitpan = false
var playfx1 = 0
var playfx2 = 0
var playfx3 = 0
var fx1pos = Vector2()

var opos = Vector2()
var pos = Vector2()
var hasiframe = 0

var spottimer = 0 
var spot = 0 
var spottype = 0
var treesize = 0
var inlight = 0
var treesway = 0
var treeswing = 0
var lightcd = 0

@onready var lv = $"../StatsUI/BallStatDisplay/BattleBar/LV"
@onready var meter_manager = $"../MeterManager"
@onready var weapon_hitbox = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox"
@onready var rotater = $"../Rotater"

@onready var hit_processor = $"../HitProcessor"

var apple=load("res://Balls/Fighters/Verdi/AppleProj.tscn")
var petal=load("res://Balls/Fighters/Verdi/PetalProj.tscn")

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
		if "Tree" in _id:
			treesway = 20
		%Fx1.position = closest_ball(ball).position
		fx1pos = closest_ball(ball).position
		if victim.is_in_group("AntiInteract"):
			return
				
	if is_instance_valid(closest_ball(ball)):
		if victim==closest_ball(ball) && !victim.is_in_group("AntiInteract"):
			if "Tree" in _id:
				treesway = 20
			treesize = max(0,treesize - 0.2)
		
	if victim==ball:
		if level <= 2:
			treeswing += 40 - level*6
		sc.set_base_stat("Rotater.rotation_rate",12.0)
		treesway = 20
		swingex = -80
		inlight += int((130 - $"../StatsUI/BallStatDisplay/BattleBar/Healthbar/Healthbar".value)/6)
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
	
	var pos = ball.position
	

	if is_instance_valid(closest_ball(ball)):
		opos = closest_ball(ball).position
	##FX

	if playfx1 > 0:
		if playfx1 == 30:
			%Fx1.position = ball.position
			%Fx1.visible = true
			fx1pos = ball.position 
		%Fx1.position = Vector2(0,0)
		%Fx1.scale = Vector2(playfx2/30.0,playfx2/30.0)
		playfx1 -= 3
		if playfx1 == 3:
			%Fx1.visible = false
		
	if !HitstopManager.hitstopped:
		if treeswing > 0 or level >= 3:
			treeswing -= 1
			if treeswing > 40:
				meter_manager.gain_meter(0.05)
			if treeswing == 1 or level >= 3:
				sc.set_base_stat("Rotater.rotation_rate",2.8)
			
		if treesway > 0:
			treesize = max(0, treesize - 0.008)
			if level >= 3:
				%Weapon3.texture = preload("res://Balls/Fighters/Verdi/Verditree3ex.png")
				%Weapon4.texture = preload("res://Balls/Fighters/Verdi/Verditree4ex.png")
				if treesway % 4 == 0:
					%Weapon3.rotation_degrees = randi_range(70,110)
					%Weapon4.rotation_degrees = randi_range(70,110)
				if treesway == 20:
					if level >= 4:
						spawn_thing(apple)
					if level == 3:
						spawn_thing(petal)
					%sfxTing.playing = true
				treesway -= 1
		else:
			%Weapon3.texture = preload("res://Balls/Fighters/Verdi/Verditree3.png")
			%Weapon4.texture = preload("res://Balls/Fighters/Verdi/Verditree4.png")
			%Weapon3.rotation_degrees = 90
			%Weapon4.rotation_degrees = 90
		
		if meter_manager.meter < 98:
			meter_manager.gain_meter(0.08 - level*0.02)
		if meter_manager.is_full():
			if level < 3:
				meter_manager.clear_meter()
			if level == 1:
				%sfxGrow2.playing = true
				sc.set_base_stat("Hitbox.active",false)
				sc.set_base_stat("Hitbox2.active",true)
				%WeaponHitbox.visible = false
				%WeaponHitbox2.visible = true
				level = 2
			elif level == 2:
				%sfxGrow2.playing = true
				sc.set_base_stat("Hitbox2.active",false)
				sc.set_base_stat("Hitbox3.active",true)
				sc.set_base_stat("ClashBouncer3.projectile_deflecter",true)
				sc.set_base_stat("ClashBouncer4.projectile_deflecter",true)
				%WeaponHitbox2.visible = false
				%WeaponHitbox3.visible = true
				level = 3
			elif level == 3:
				%sfxFinal.playing = true
				sc.set_base_stat("Hitbox3.active",false)
				sc.set_base_stat("Hitbox4.active",true)
				sc.set_base_stat("ClashBouncer3.projectile_deflecter",true)
				sc.set_base_stat("ClashBouncer4.projectile_deflecter",true)
				$"../Visuals/Default".texture = preload("res://Balls/Fighters/Verdi/VerdiBallB.png")
				$"../Visuals/Hurt".texture = preload("res://Balls/Fighters/Verdi/VerdiBallD.png")
				%WeaponHitbox3.visible = false
				%WeaponHitbox4.visible = true
				EventManager.special_move(ball,load("res://Balls/Fighters/Verdi/VerdiFinal.png"),"res://Sounds/roblox-game-type-rocket-sound-fx_A#_minor.wav")
				level = 4
		%TreeDmgtext.text = str(min(8,int(0.0 + treesize/2.2) + (level - 1)))
		var treedmg = min(8,int(0.0 + treesize/2.2) + (level - 1))
		if treedmg == 8:
			$"../StatsUI/BallStatDisplay/BattleBar/TreeDmg".modulate = Color("f70004")
		else:
			$"../StatsUI/BallStatDisplay/BattleBar/TreeDmg".modulate = Color("ffffff")
		sc.set_base_stat("HitboxDamager.damage",treedmg )
		sc.set_base_stat("HitboxDamager2.damage",treedmg )
		sc.set_base_stat("HitboxDamager3.damage",treedmg )
		sc.set_base_stat("HitboxDamager4.damage",treedmg )
		if treesize > 0 + level + 0.01:
			var inrange = int(abs(ball.global_position.x - %Fx2.global_position.x) <= 140) * int(spot <= 850) * int(spottimer > 30) 
			if !inrange:
				treesize -= 0.04
		else:
			if treesize < 0 + level - 0.01:
				treesize += 0.01
		%WeaponHolder.scale = Vector2(0.8 + treesize/8.0,0.8 + treesize/8.0)
		var inrange = int(abs(ball.global_position.x - %Fx2.global_position.x) <= 140) * int(spot <= 850) * int(spottimer > 30) 
		spot += 1
		spottimer += 1
		if inrange:
			ball.velocity = 150.0
			inlight += 1
			lightcd += 1
			if spottype % 2 == 0 or level >= 4:
				treesize += 0.025
			else:
				if meter_manager.meter < 95:
					meter_manager.gain_meter(max(0,0.15 - level/50.0))
			if inlight >= 20 && lightcd > 6:
				inlight -= 20
				lightcd = 0
				sc.set_base_stat("HealthManager.health",sc.get_stat("HealthManager.health")+0.3)
				if spottype % 2 == 0 or level >= 4:
					treesize += 1
					%sfxGrow.playing = true
				else:
					meter_manager.gain_meter(10 - level*2)
					SoundQueue.play("res://Sounds/bubble-perc_C.wav",0.0,1.2)
			if spottimer % 10 <= 4:
				if spottype % 2 == 0 or level >= 4:
					$"../Visuals".modulate = Color("beff69")
				else:
					$"../Visuals".modulate = Color("85c6ff")
			else:
				$"../Visuals".modulate = Color("ffffff")
		else:
			ball.velocity = 450.0
			$"../Visuals".modulate = Color("ffffff")
		if spot <= 60:
			if inrange:
				spot += 2
			else:
				spot += 2.5
			if %Fx2.modulate.a < 1.0:
				%Fx2.modulate.a += 0.05
		elif spot <= 800:
			if inrange:
				spot += 2
			else:
				spot += 4
		elif spot <= 860:
			if inrange:
				spot += 2
			else:
				spot += 3
			if %Fx2.modulate.a > 0.0:
				%Fx2.modulate.a -= 0.05
		if spot >= 860:
			spot = 0
			spottype += 1
			if spottype % 2 == 0 or level >= 4:
				%Fx2.texture = preload("res://Balls/Fighters/Verdi/VerdirSun.png")
			else:
				%Fx2.texture = preload("res://Balls/Fighters/Verdi/VerdiRain.png")
		%Fx2.position.x = (spot*(1 - (spottype%2)*2) + 200*(1 + (spottype%2)*4.7)) - pos.x
		%Fx2.position.y = 360 - pos.y
		
	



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
