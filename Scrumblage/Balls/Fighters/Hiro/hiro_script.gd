extends BehaviourScript
var level = 1
@onready var lv = $"../StatsUI/BallStatDisplay/BattleBar/LV"
@onready var meter_manager = $"../MeterManager"
@onready var weapon_hitbox = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox"
@onready var rotater = $"../Rotater"

@onready var hit_processor = $"../HitProcessor"

var f_res=load("res://Balls/Fighters/Hiro/Fireball.tscn")
var counter:float=0.0
var fb_dmg=4
func _ready():
	super()
	sc=ball.stat_controller
	weapon_hitbox.hit_weapon.connect(mid_gain)
	$Looper.trigger.connect(fire_ball)
	
	$GainHurt.multiplier=level_scaler()*2.5

func hit_process(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var dmg = data["DAMAGE"]
	var _id = data["ID"]
	
	if attacker==ball:
		if victim.is_in_group("AntiInteract"):
			return
		#StatusEffectManager.set_effect(victim,"BURNING",1,{"SOURCE":ball})
		#StatusEffectManager.set_effect(victim,"FREEZE",3)
		#StatusEffectManager.set_effect(victim,"TOXIC",3)
		#StatusEffectManager.set_effect(victim,"ELECTRO",2)
		#StatusEffectManager.set_effect(victim,"HEALING",3)
		#StatusEffectManager.set_effect(victim,"SLEEPING",2)
		#StatusEffectManager.set_effect(victim,"BRITTLE",20)
	
	
func level_scaler()->float:
	var scale=1.0
	if level!=3:
		scale=pow(float(3-level)/3.0,1.3)
		
	return scale
	
func _physics_process(delta):
	if HitstopManager.hitstopped:
		return
		
	
	if meter_manager.is_full():
		level_up()



func mid_gain(area):
	meter_manager.gain_meter(7.5*level_scaler())
	
		
	
##Fireball hit
func fhit(amt:float,fball):
	if fball.team==ball.team:
		meter_manager.gain_meter(amt*level_scaler())
	
func fire_ball():
	var dir = Global.dir_closest_ball(ball)
	if dir == Vector2.ZERO or true:
		dir = Vector2.RIGHT.rotated(rotater.rotation)
	var newf = spawn_thing(f_res)
	
	var fs=newf.get_node("FireballScript")
	fs.fb_dmg=fb_dmg
	fs.connected.connect(fhit.bind(newf))
	
	newf.set_velocity(dir*1050)
	
	
func level_up():
	if level<3:
		SoundQueue.play("res://Sounds/chiptune-fx-level-up_G_minor.wav",0.9,1)
		HitstopManager.set_histop(0.65)
		level+=1
		lv.text="LV:"+str(level)
		if level==2:
			meter_manager.clear_meter()
			sc.set_base_stat("WeaponHolder.scale",Vector2(1.35,1.35))
			sc.set_base_stat("HitboxDamager.damage",7)
			sc.set_base_stat("HitboxDamager.crit_chance",0.065)
		
			sc.set_base_stat("Ball.bounce_speed_boost",380)
			sc.set_base_stat("Rotater.bounce_spin_boost",6)
			sc.set_base_stat("Rotater.rotation_rate",3.5)
			popup_effect()
			$GainHit.multiplier=3.15*level_scaler()
		if level==3:
			sc.set_base_stat("WeaponHolder.scale",Vector2(1.85,1.85))
			sc.set_base_stat("HitboxDamager.damage",10)
			sc.set_base_stat("HitboxDamager.crit_chance",0.12)
			sc.set_base_stat("HitboxDamager.self_knockback",400)
			sc.set_base_stat("HitboxDamager.self_knockback",0.0)
			$GainHit.multiplier=2*level_scaler()
			
		
			sc.set_base_stat("Ball.bounce_speed_boost",420)
			sc.set_base_stat("Rotater.bounce_spin_boost",9)
			sc.set_base_stat("Rotater.rotation_rate",2)
			sc.set_base_stat("Rotater.normalizer_rate",10)
			sc.set_base_stat("ClashBouncer.cleave",true)
			
			sc.set_base_stat("Mood.trigger_chance",0.3)

			$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Weapon".visible=false
			$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/WeaponMax".visible=true
			popup_effect()
		
	$GainHurt.multiplier=level_scaler()*2.5
			
func popup_effect():
	return
