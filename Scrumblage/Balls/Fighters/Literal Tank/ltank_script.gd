extends BehaviourScript
var level = 1
@onready var lv = $"../StatsUI/BallStatDisplay/BattleBar/LV"
@onready var meter_manager = $"../MeterManager"
@onready var weapon_hitbox = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox"
@onready var rotater = $"../Rotater"

@onready var hit_processor = $"../HitProcessor"

var bullet_res = load("res://Balls/Fighters/Literal Tank/LTankBullet2.tscn")
var canon_res = load("res://Balls/Fighters/Literal Tank/Canon.tscn")

var attacktype = 0
var attack1 = 0
var attack2 = 0
var attack3 = 0
var ranover = 0
var treverse = 0

var plating = 180

var meltdown = 0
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
func _customhitfx3(dealt_damage,hitstop_override,victim):
	if is_instance_valid(closest_ball(ball)):
		var data_dict={"DAMAGE":dealt_damage,
			"ATTACKER":ball,
			"VICTIM":victim,}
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
		treverse = 95
		if is_instance_valid(closest_ball(ball)):
			if !victim.is_in_group("AntiInteract"):
				if victim==closest_ball(ball):
					if _id == "TankRun":
						sc.set_base_stat("ContactDamager.enabled",false)
						%sfxRanover.playing = true
						%sfxRanover2.playing = true
					pass
		
	if victim==ball:
		if is_instance_valid(closest_ball(ball)):
			if attacker == closest_ball(ball):
				treverse = 40
			if attack1 > 0 && attacker != closest_ball(ball):
				%sfxRanover.playing = true
				%sfxRanover2.playing = true
				_customhitfx3(4,0.12,attacker)
			pass
		
var pos = Vector2()
var opos = Vector2()
var vel = Vector2()
var timer = 0
var halfplate = 0

		
func _physics_process(delta):
	pos = ball.position
	timer += 1
	var meltdowning = int(meltdown > 0)
	var current_hp = $"../StatsUI/BallStatDisplay/BattleBar/Healthbar/Healthbar".value
	
	if current_hp < plating:
		meter_manager.gain_meter((plating - current_hp)*6)
		if meltdowning:
			print(plating - current_hp)
			%sfxPlating.playing = true
			if plating - current_hp >= 2:
				sc.set_base_stat("HealthManager.health",min(current_hp + 1, plating))
				print("reduce1")
				if plating - current_hp >= 3:
					print("reduce2")
					sc.set_base_stat("HealthManager.health",min(current_hp + 2, plating))
			else:
				halfplate += 1
				if halfplate >= 2:
					halfplate -= 2
					sc.set_base_stat("HealthManager.health",current_hp + 1)
					
	plating = current_hp
		
	if ranover > 0:
		ranover -= 1
		if ranover == 20 or ranover == 10:
			_customhitfx(1.0,0.12)
			%sfxRun2.playing = true
	if timer % 4 == 3:
		if meltdowning && attack3 <= 20:
			$"../Visuals/Default".offset = Vector2(randi_range(-14,14),randi_range(-14,14))
		%Tank1.offset = Vector2(randi_range(-4 - meltdowning*10,4 + meltdowning*10),randi_range(-4 - meltdowning*10,4 + meltdowning*10))
	if timer % 4 == 0:
		%Tank2.offset = Vector2(randi_range(-4 - meltdowning*10,4 + meltdowning*10),randi_range(-4 - meltdowning*10,4 + meltdowning*10))
	if timer % 4 == 1:
		%Tank3.offset = Vector2(randi_range(-4 - meltdowning*10,4 + meltdowning*10),randi_range(-4 - meltdowning*10,4 + meltdowning*10))
	if is_instance_valid(closest_ball(ball)):
		opos = closest_ball(ball).position
	vel = ball.get_velocity()
	var tankdegree = %Tank1.rotation
	var target_angle = (opos - pos).angle()
	var dir = Global.dir_closest_ball(ball)
	
	if current_hp <= 0:
		$"../Visuals/Default".texture = load("res://Balls/Fighters/Literal Tank/LTankEnd.png")
		$"../Visuals/Hurt".texture = load("res://Balls/Fighters/Literal Tank/LTankEnd.png")
		%Tank1.offset = Vector2(%Tank1.offset.x + randi_range(-4,4),%Tank1.offset.y + randi_range(-4,4))
		%Tank2.offset = Vector2(%Tank2.offset.x + randi_range(-62,22),%Tank2.offset.y + randi_range(-22,62))
		%Tank3.offset = Vector2(%Tank3.offset.x + randi_range(-22,62),%Tank3.offset.y + randi_range(-62,22))
		if %Meltdown2.emitting == false:
			%sfxExplode.playing = true
			%Meltdown2.emitting = true
			%Meltdown3.emitting = true
		if timer % 20 == 0:
			%sfxExplode2.playing = true
	if current_hp <= 90:
		if meltdown == 0: 
			%Meltdown.emitting = true
			%Smoke.emitting = true
			sc.set_base_stat("Rotater.aim_speed",0.4)
			sc.set_base_stat("Rotater2.aim_speed",0.8)
			%sfxWarn.playing = true
			meltdown = 1
	if meltdown > 0:
		if meltdown == 1: 
			ball.modulate = Color("fe0012")
		if meltdown == 30:
			ball.modulate = Color("ffffff") 
		if meltdown < 40:
			$"../Visuals/Default".texture = load("res://Balls/Fighters/Literal Tank/LTank2.png")
			%Tank1.texture = load("res://Balls/Fighters/Literal Tank/LTankTankb.png")
			%Tank2.texture = load("res://Balls/Fighters/Literal Tank/LTankTank2b.png")
			%Tank1.offset = Vector2(randi_range(-40,40),randi_range(-40,40))
			%Tank2.offset = Vector2(randi_range(-40,40),randi_range(-40,40))
			%Tank2.offset = Vector2(randi_range(-40,40),randi_range(-40,40))
		meltdown += 1
	if !HitstopManager.hitstopped && current_hp > 0:
		meter_manager.gain_meter(0.3 + meltdowning*0.9)
		
		if meltdowning:
			if timer % 10 == 0: 
				$"../Visuals/HealthLabel".modulate = Color("ff003b")
			if timer % 10 == 3: 
				$"../Visuals/HealthLabel".modulate = Color("ffffff")
			if timer % 30 == 0 && current_hp > 1:
				plating -= 1
				sc.set_base_stat("HealthManager.health",sc.get_stat("HealthManager.health")-1)
		if dir != Vector2.ZERO && attack1 <= 0:
			ball.set_velocity(dir*(90))
			
		if meter_manager.is_full():
			meter_manager.clear_meter()
			attacktype += randi_range(1,2)
			treverse = 90
			if attacktype % 3 == 0:
				attack3 = 60
				%sfxCanon.playing = true
				%CFlash.emitting = true
				%CFlash2.emitting = true
				shoot_canon()
			elif attacktype % 3 == 1:
				attack1 = 90
				%sfxRun.playing = true
			elif attacktype % 3 == 2:
				attack2 = 80
				%MuzzleFlash.emitting = true
				%MuzzleFlash2.emitting = true
		
		if attack3 > 0:
			attack3 -= 1
			if attack3 > 40:
				ball.position += Vector2.RIGHT.rotated(tankdegree) * -8
				if attack3 > 54:
					%Canonv.offset.y += 14
					$"../Visuals/Default".offset = Vector2(randi_range(-24,24),randi_range(-24,24))
				else:
					$"../Visuals/Default".offset = Vector2.ZERO
				if meltdowning:
					$"../Visuals/Default".texture = load("res://Balls/Fighters/Literal Tank/LTank2b.png")
				else:
					$"../Visuals/Default".texture = load("res://Balls/Fighters/Literal Tank/LTank1b.png")
			else:
				if attack3 == 40:
					if meltdowning:
						$"../Visuals/Default".texture = load("res://Balls/Fighters/Literal Tank/LTank2.png")
					else:
						$"../Visuals/Default".texture = load("res://Balls/Fighters/Literal Tank/LTank1.png")
				%Canonv.offset.x = 0
				if %Canonv.offset.y > 0:
					%Canonv.offset.y -= 1
		else:
			if %Canonv.offset.y > 0:
					%Canonv.offset.y -= 1
		if attack1 <= 0:
			treverse -= 1
			if treverse <= 0:
				ball.position += Vector2.RIGHT.rotated(tankdegree) * (0.8 - max(0,(30 + treverse)/30))
			else:
				ball.position += Vector2.RIGHT.rotated(tankdegree) * -4
				%Tank1.rotation = lerp_angle(%Tank1.rotation, target_angle, 0.02)
			%Tank1.rotation = lerp_angle(%Tank1.rotation, target_angle, 0.02 + meltdowning*0.02)
			#$"../CollisionShape2D".rotation_degrees = %Tank1.rotation_degrees
			
		if attack2 > 0:
			attack2 -= 1
			if attack2 > 50:
				meter_manager.gain_meter(0.5)
				%MGv.offset = Vector2(randi_range(-20,20),randi_range(-20,20))
				ball.position = Vector2(move_toward(pos.x, opos.x, -2),move_toward(pos.y, opos.y, -4))
				ball.bounce_sfx = ""
				if attack2 % 10 == 0:
					%sfxFire2.playing = true
				if attack2 % 10 == 5:
					%sfxFire3.playing = true
				if attack2 % 5 == 0:
					%sfxFire.playing = true
					shoot_bullet()
					ball.position = Vector2(move_toward(pos.x, opos.x, -16),move_toward(pos.y, opos.y, -16))
				$"../Visuals/Default".offset = Vector2(randi_range(-24,24),randi_range(-24,24))
				if meltdowning:
					$"../Visuals/Default".texture = load("res://Balls/Fighters/Literal Tank/LTank2b.png")
				else:
					$"../Visuals/Default".texture = load("res://Balls/Fighters/Literal Tank/LTank1b.png")
			else:
				$"../Visuals/Default".offset = Vector2.ZERO
				if meltdowning:
					$"../Visuals/Default".texture = load("res://Balls/Fighters/Literal Tank/LTank2.png")
				else:
					$"../Visuals/Default".texture = load("res://Balls/Fighters/Literal Tank/LTank1.png")
				%MGv.offset = Vector2.ZERO
				ball.position = Vector2(move_toward(pos.x, opos.x, 1),move_toward(pos.y, opos.y, 1))
				ball.bounce_sfx = "res://Sounds/heavy_bounce.wav"
				
		if attack1 > 0:
			attack1 -= 1
			if attack1 > 70:
				ball.modulate = Color("58d3ff")
				sc.set_base_stat("HitProcessor.immune",true)
				meter_manager.gain_meter(0.5)
				%Tank1.rotation = lerp_angle(%Tank1.rotation, target_angle, 0.1 + meltdowning*0.1)
				ball.position += Vector2.RIGHT.rotated(tankdegree) * -10
			elif attack1 > 40:
				if attack1 == 70:
					sc.set_base_stat("ContactDamager.enabled",true)
				#sc.set_base_stat("HitProcessor.immune",true)
				if ranover > 0 && attack1 < 42:
					attack1 = 42
				if dir == Vector2.ZERO:
					return
				%Tank2.offset = Vector2(randi_range(-24,24),randi_range(-24,24))
				ball.position += Vector2.RIGHT.rotated(tankdegree) * 20
			if attack1 == 50:
				sc.set_base_stat("HitProcessor.immune",false)
			if attack1 <= 40:
				ball.modulate = Color("ffffff")
				attack1 -= 1
				ball.set_collision_layer_value(5, true)  
				ball.set_collision_mask_value(5, true) 
				sc.set_base_stat("ContactDamager.enabled",false)
		$"../Visuals/Hurt".texture = $"../Visuals/Default".texture
		$"../Visuals/Hurt".offset = $"../Visuals/Default".offset
		return
		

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

func shoot_bullet():
	var dir = Vector2.RIGHT.rotated(%MG.rotation)
	var newb = spawn_thing(bullet_res)
	newb.set_velocity(dir*850)
	newb.global_position=$"../MG/WeaponHolder/WeaponFlipper/WeaponHitbox".global_position
	
	
func shoot_canon():
	var dir = Vector2.RIGHT.rotated(%MG.rotation)
	var newb = spawn_thing(canon_res)
	newb.set_velocity(dir*450)
	newb.global_position=$"../Canon/WeaponHolder/WeaponFlipper/WeaponHitbox".global_position
			
func popup_effect():
	return
