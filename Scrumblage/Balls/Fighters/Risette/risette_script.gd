extends BehaviourScript

@onready var lv = $"../StatsUI/BallStatDisplay/BattleBar/LV"
@onready var meter_manager = $"../MeterManager"
@onready var weapon_hitbox = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox"
@onready var rotater = $"../Rotater"
@onready var hit_processor = $"../HitProcessor"
@onready var health_manager = $"../HealthManager"

var Pn1 = preload("res://Balls/Fighters/Risette/RisetFXPL.tscn")
var Pn2 = preload("res://Balls/Fighters/Risette/RisetFXPR.tscn")
var Pn1X = preload("res://Balls/Fighters/Risette/RisetFXPL2.tscn")
var Pn2X = preload("res://Balls/Fighters/Risette/RisetFXPR2.tscn")
var PnHit = preload("res://Balls/Fighters/Risette/RisetFXPhit.tscn")

var stand = load("res://Balls/Fighters/Risette/Risette_Stand.tscn")

signal hit

var leftright = 0
var orders = []
var timestoptarget = []
func order(action: Callable, ticks: int):
	
	orders.append({
		"time": ticks,
		"action": action
	})
	
func spawn_particle_effect(particle_effect:PackedScene, pos:Vector2, dir = Vector2.RIGHT, rotation = 0):
	
	var obj = particle_effect.instantiate()
	add_child(obj)
	obj.rotation = Vector2(cos(deg_to_rad(rotation + 90)), sin(deg_to_rad(rotation + 90))).angle()
	
	for child in obj.get_children():
		if child is CPUParticles2D:
			child.z_as_relative = false
			child.z_index = 5
			child.emitting = true
			if "P" in child.name:
				child.local_coords = true
				child.one_shot = true
			if "Hit" in child.name:
				child.one_shot = true
				
				
	obj.position = pos
	var facing = - 1 if dir.x < 0 else 1
	#if facing < 0:
		#obj.rotation = (dir * Vector2( - 1, - 1)).angle()
	#else :
		#obj.rotation = dir.angle()
	obj.scale.x = facing
	
func _customhitfx3(dealt_damage,hitstop_override,victim):
	if is_instance_valid(closest_ball(ball)) && is_instance_valid(victim):
		var data_dict={"DAMAGE":dealt_damage,
			"ATTACKER":ball,
			"VICTIM":victim,
			"CRIT_CHANCE":0.0,
			"CRIT_MULTIPLIER":2.0,}
		if hitstop_override !=-1:
			data_dict["HITSTOP_OVERRIDE"]=hitstop_override
		EventManager.hit.emit(data_dict)
		victim.position.x += randi_range(-30,30)
		victim.position.y += randi_range(-30,30)
		spawn_particle_effect(PnHit,victim.position,Vector2.ZERO,0)
		hit.emit()
		EventManager.shake.emit(0.2)
		
func all_enemies(ball):
	if get_tree() == null:
		return []

	var group = get_tree().get_nodes_in_group("Main")
	var enemies = []

	for b: BallBodyBase in group:
		if b == ball:
			continue
		if b.team == ball.team:
			continue
		if b.enabled == false:
			continue

		enemies.append(b)

	return enemies
	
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
	
func _ready():
	super()
	sc=ball.stat_controller


func hit_process(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var dmg = data["DAMAGE"]
	var _id = data["ID"]
	
	if attacker==ball && is_instance_valid(victim):
		if "TS" in _id:
			timestoptarget.append({
			"target": victim,
			"pos": victim.position
			})
			print(victim)
			print(victim.position)
		if "Clock" in _id:
			if is_instance_valid(closest_ball(ball)):
				if victim==closest_ball(ball) && !victim.is_in_group("AntiInteract"):
					meter_manager.gain_meter(30)
					%TCross2.emitting = true 
					%sfxClockhit.playing = true
		if "Punch" in _id:
			meter_manager.gain_meter(7)
			if victim.position == null: 
				victim.position = Vector2.ZERO
			leftright += 1
			if "Punchl" in _id:
				if zwrd <= 0:
					spawn_particle_effect(PnHit,victim.position,Vector2(0,0),0)
					if leftright % 2 == 0:
						%sfxPl.playing = true
						spawn_particle_effect(Pn1,pos,Vector2(1,0),rad_to_deg((victim.position - pos).angle()))
					else:
						%sfxPr.playing = true
						spawn_particle_effect(Pn2,pos,Vector2(1,0),rad_to_deg((victim.position - pos).angle()))
				else: 
					victim.position.x += randi_range(-25,25)
					victim.position.y += randi_range(-25,25)
					storedamage += 1
					if leftright % 2 == 0:
						order(func():_customhitfx3(1,0.14,victim), zwrd + storedamage*5)
						order(func(): %sfxPl2.playing = true, zwrd + storedamage*5)
						storedamage += 1
						order(func():_customhitfx3(1,0.14,victim), zwrd + storedamage*5)
						order(func(): %sfxPl2.playing = true, zwrd + storedamage*5)
						
						%sfxTS.playing = true
						spawn_particle_effect(Pn1X,pos,Vector2(1,0),rad_to_deg((victim.position - pos).angle()))
					else:
						order(func():_customhitfx3(1,0.14,victim), zwrd + storedamage*5)
						order(func(): %sfxPr2.playing = true, zwrd + storedamage*5)
						storedamage += 1
						order(func():_customhitfx3(1,0.14,victim), zwrd + storedamage*5)
						order(func(): %sfxPr2.playing = true, zwrd + storedamage*5)
						%sfxTS2.playing = true
						spawn_particle_effect(Pn2X,pos,Vector2(1,0),rad_to_deg((victim.position - pos).angle()))
		if is_instance_valid(closest_ball(ball)):
			if victim==closest_ball(ball) && !victim.is_in_group("AntiInteract"):
				pass

	if victim==ball:
		pass
		#StatusEffectManager.set_effect(victim,"BURNING",1,{"SOURCE":ball})
		#StatusEffectManager.set_effect(victim,"FREEZE",3)
		#StatusEffectManager.set_effect(victim,"TOXIC",3)
		#StatusEffectManager.set_effect(victim,"ELECTRO",2)
		#StatusEffectManager.set_effect(victim,"HEALING",3)
		#StatusEffectManager.set_effect(victim,"SLEEPING",2)
		#StatusEffectManager.set_effect(victim,"BRITTLE",20)
	
var pos = Vector2(0,0)
var opos = Vector2(0,0)
var vel = Vector2()
var timer = 0
var standon = false
var futureself = null
var futurehp = 0
var storedamage = 0
var travelback = -20

func _physics_process(delta):
	
	pos = ball.position
	if is_instance_valid(closest_ball(ball)):
		opos = closest_ball(ball).position
	vel = ball.get_velocity()
	var current_hp = $"../StatsUI/BallStatDisplay/BattleBar/Healthbar/Healthbar".value
	
	for i in range(orders.size() - 1, -1, -1):
		orders[i].time -= 1

		if orders[i].time <= 0:
			orders[i].action.call()
			orders.remove_at(i)
	
	if zwrd > 0:
		$"../TimeStopBox".scale = Vector2(1 - int(zwrd%4 == 0), 1 - int(zwrd%4 == 0))
		%TSbar.visible = true
		%TSbar.value = zwrd/2.0
		$"../TimeStopBox/PunchHit".stat_name = "TS" + str(zwrd)
		$"../TimeStopBox".id = "TS" + str(zwrd)
		meter_manager.meter = 0
		$GainHit.enabled = false
		$GainHit2.enabled = false
		$GainHit3.enabled = false
		$GainHit4.enabled = false
		$"../PunchHitbox/CollisionShape2D2".scale = Vector2(1.8,1.8)
		$"../PunchHitbox2/CollisionShape2D2".scale = Vector2(1.8,1.8)
		sc.set_base_stat("HitboxDamager2.damage",0)
		if zwrd > 65 && storedamage > 0:
			standrush()
		if zwrd > 15:
			for enemy in timestoptarget:
				if is_instance_valid(enemy["target"]):
					if zwrd > 30:
						StatusEffectManager.set_effect(enemy["target"],"TIMESTOP",0.1)
						enemy["target"].freeze_physics = true
					else:
						enemy["target"].freeze_physics = false
					enemy["target"].position = enemy["pos"]
					if (enemy["target"].normalizer_rate == 20.1):
						if zwrd < 140:
							standretreat()
							futureself.get_node("RisetteStandScript").standretreat()
							enemy["target"].position.x = enemy["pos"].x + randi_range(-45,45)
							enemy["target"].position.y = enemy["pos"].y + randi_range(-45,45)
						if zwrd > 2 && zwrd <= 90:
							spawn_particle_effect(PnHit,enemy["target"].position,Vector2(),0)
							EventManager.shake.emit(0.8)
							HitstopManager.set_histop(0.4)
							%sfxSup3.playing = true
							%sfxClockhit3.playing = true
							%Timestopvisual.modulate.a = 0.0
							zwrd = 2
		EventManager.round_time += 1/60.0
		sc.set_base_stat("Clock.active",false)
		$"../Rotater".visible = false
		if zwrd < 35:
			standretreat()
		if zwrd == 10:
			spawn_particle_effect(PnHit,pos,Vector2(),0)
			%sfxSup3.playing = true
		if zwrd == 1:
			sc.set_base_stat("TimeStop.active",false)
			%TSbar.visible = false
			$GainHit.enabled = true
			$GainHit2.enabled = true
			$GainHit3.enabled = true
			$GainHit4.enabled = true
			timestoptarget.clear()
			sc.set_base_stat("HitProcessor.immune",false)
			spawn_particle_effect(PnHit,pos,Vector2(),0)
			$"../PunchHitbox/CollisionShape2D2".scale = Vector2(1,1)
			$"../PunchHitbox2/CollisionShape2D2".scale = Vector2(1,1)
			sc.set_base_stat("HitboxDamager2.damage",1)
			sc.set_base_stat("HitProcessor.immune",false)
			$"../Rotater".visible = true
			sc.set_base_stat("Clock.active",true)
		zwrd -= 1
	if futureself != null:
		futureself.get_node("RisetteStandScript").zwrd = zwrd
		if current_hp <= futurehp:
			travelback += 1
			timer = -10
			sc.set_base_stat("HealthManager.health",futurehp)
			ball.set_collision_layer_value(5,false)
			ball.set_collision_layer_value(6,false)
			ball.set_collision_layer_value(7,false)
			ball.set_collision_mask_value(5,false)
			sc.set_base_stat("Clock.active",false)
			$"../Visuals/Default".visible = false
			$"../Visuals/Hurt".visible = false
			$"../Rotater".visible = false
			$"../HealthManager".defeat_when_0 = true
			if travelback < 60:
				if travelback == 0:
					spawn_particle_effect(PnHit,pos,Vector2(),0)
				if travelback == 40:
					$"../TimeTravel".texture = load("res://Balls/Fighters/Risette/Risette4.png")
				$"../TimeTravel".visible = true
				$"../TimeTravel2".visible = true
				$"../TimeTravel2".offset = (Vector2(randi_range(-10,10),randi_range(-10,10)))
			elif travelback < 120:
				if travelback == 60:
					%TimeStop6.emitting = true
					order(func():%TimeStop6.emitting = false,5)
					%sfxClockhit2.playing = true
					%sfxSup3.playing = true
					spawn_particle_effect(PnHit,pos,Vector2(),0)
					$"../TimeTravel2".texture = load("res://Balls/Fighters/Risette/Risette7.png")
				if travelback < 80:
					$"../TimeTravel2".offset = (Vector2(randi_range(-15,15),randi_range(-15,15)))
				else:
					$"../TimeTravel2".offset = Vector2.ZERO
				$"../TimeTravel".rotation_degrees += (travelback - 60)
				if travelback > 80:
					$"../TimeTravel".scale.x -= 0.01
					$"../TimeTravel".scale.y -= 0.01
					$"../TimeTravel2".modulate.a -= 0.015
				if travelback > 80 && travelback % 4 == 0:
					spawn_particle_effect(PnHit,pos,Vector2(),0)
				if travelback == 111:
					$"../TimeTravel".visible = false
					$"../TimeTravel2".visible = false
			if travelback > 120:
				ball.set_velocity(Vector2(0,0))
				sc.set_base_stat("HitProcessor.immune",true)
				$"../Visuals".visible = false
				$GainHit.multiplier = 10.0
				$GainHit2.multiplier = 10.0
				$GainHit3.multiplier = 10.0
				$GainHit4.multiplier = 10.0
				ball.position = futureself.position
				sc.set_base_stat("HealthManager.health",futureself.get_node("RisetteStandScript").current_hp)
				if futureself.get_node("RisetteStandScript").current_hp <= 0:
					futurehp = -999
					sc.set_base_stat("HealthManager.health",1)
					
		if futurehp == -999:
			futurehp = -1000
			sc.set_base_stat("HealthManager.health",0)
	if !HitstopManager.hitstopped or zwrd > 0:
		if standon == false:
			meter_manager.gain_meter(0.1)
		timer += 1
		sc.set_base_stat("PunchHitbox1.active",int(timer % 12 == 0))
		sc.set_base_stat("PunchHitbox2.active",int(timer % 12 == 6))
		
		if meter_manager.is_full() && standon == false:
			$"../HealthManager".defeat_when_0 = false
			standon = true
			meter_manager.clear_meter()
			var standopowah:BallBodyBase = spawn_thing(stand)
			ball.get_parent().call_deferred("add_child",standopowah)
			futureself = standopowah
			standopowah.get_node("HealthManager").max_health=(max(1,int(health_manager.health/2.0)))
			standopowah.get_node("HealthManager").set_health(max(1,int(health_manager.health/2.0)))
			futurehp = max(1,int(health_manager.health/2.0))
			
		if meter_manager.is_full() && standon == true:
			meter_manager.clear_meter()
			storedamage = 0
			%sfxSup.playing = true
			%TimeStop2.emitting = true
			%TSaura.emitting = true
			sc.set_base_stat("HitProcessor.immune",true)
			%Timestopvisual.modulate.a = 1.0
			order(func():sc.set_base_stat("TimeStop.active",true),30)
			order(func():EventManager.shake.emit(0.8),30)
			order(func():%TimeStop1.emitting = true,30)
			order(func():%TimeStop3.emitting = true,30)
			order(func():%TimeStop4.emitting = true,30)
			order(func():%TimeStop5.emitting = true,30)
			order(func():%TimeStop1.emitting = false,36)
			order(func():%TimeStop3.emitting = false,36)
			order(func():%TimeStop4.emitting = false,36)
			order(func():%TimeStop5.emitting = false,36)
			order(func():%TimeStop2.emitting = false,36)
			order(func():%TSaura.emitting = false,31 + 186)
			order(func():zwrd = 180,30)
			order(func():%sfxSup2.playing = true,30)
			order(func():%sfxZWRD.playing = true,30)
			order(func():standrush(),20)
			StatusEffectManager.effect_list.merge(extra_effects)
					
##Fireball hit
var zwrd = 0
var freezepos = Vector2(0,0)
var extra_effects = {
	"TIMESTOP": preload("res://Balls/Fighters/Risette/Timestop.tscn"),
}
func popup_effect():
	return
	
func standrush():
	var dir = Global.dir_closest_ball(ball)
	if dir == Vector2.ZERO:
		return
	
	ball.set_velocity(dir*(ball.get_velocity().length()))
	
func standretreat():
	ball.bounce.emit()
	var dir = Global.dir_closest_ball(ball)
	if dir == Vector2.ZERO:
		return
	if ball.position.x < 1100 && ball.position.x > 250:
		ball.position.x = move_toward(pos.x, opos.x, -8)
	if ball.position.y < 700 && ball.position.y > 100:
		ball.position.y = move_toward(pos.y, opos.y, -8)
