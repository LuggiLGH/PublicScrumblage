extends BehaviourScript
@onready var health_manager = $"../HealthManager"
@onready var vision_rotater = $"../VisionRotater"
@onready var vision_sprite = $"../VisionRotater/PointLight2D"
@onready var rotater = $"../Rotater"
@onready var hitbox = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox"
@onready var hitbox_damager = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/HitboxDamager"
@onready var vision_area = $"../VisionRotater/Area2D"
@onready var point_light_2d = $"../VisionRotater/PointLight2D"
@onready var meter_manager = $"../MeterManager"
var counter:float=0.0
var slept:Array=[]
var sleep_strength:float=1.0

func _ready():
	super()
	hitbox.hit_ball.connect(prehit)
	sleep_text()
	if ball.skin == "Summer":
		$"../VisionRotater/PointLight2D".texture=load("res://Balls/Fighters/Somnia/VisionConeOcean.png")
		$"../VisionRotater/PointLight2D".color=Color(0.28, 0.11, 0.009, 1.0)


##Override onhit for hitbox to make sleeping targets get critted.
func prehit(body:BallBodyBase):
	if body.team==ball.team:
		return
	var dir = (ball.global_position.direction_to(body.global_position)).normalized()

	var dealt_damage=hitbox_damager.damage
	var crit_chance=0.0
	if StatusEffectManager.get_effects(body).has("SLEEPING"):
		crit_chance=1.0
		
	var data_dict={"DAMAGE":dealt_damage,
		"ATTACKER":ball,
		"VICTIM":body,
		"KNOCKBACK":hitbox_damager.knockback,
		"DIRECTION":dir,
		"SELF_KNOCKBACK":hitbox_damager.self_knockback,
		"CRIT_CHANCE":crit_chance,
		"CRIT_MULTIPLIER":hitbox_damager.crit_multiplier,
		"TYPE":hitbox.type,
		"SFX":"res://Sounds/hurt_sfx.wav"}
			
	EventManager.hit.emit(data_dict)
	hitbox_damager.hit.emit()
	
var flashing=0.0

func flash():
	SoundQueue.play("res://Sounds/synthwave-pack-music-box-synth_C_minor.wav",1,0.6)
	slept.clear()
	point_light_2d.energy=2
	var tween = create_tween()
	tween.tween_property(point_light_2d,"energy",0.6,0.5)
	flashing=0.3
	sleep_strength=sleep_val()
	sleep_text()
	

func sleep_text():
	var future_val=sleep_val()
	future_val=round(future_val*10.0)/10.0
	$"../StatsUI/BallStatDisplay/LV".text="SLEEP: "+str(future_val)


var sleep_amount=1.0
func sleep_val():
	return sleep_amount
	
	var ratio = float(meter_manager.meter) / meter_manager.max_meter
	return lerp(0.3, 5.0, clamp(ratio, 0.0, 1))

var gain_m=5
func hit_process(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var critted = data["CRIT"]
	if attacker==ball:
		if victim.is_in_group("AntiInteract"):
			return
		meter_manager.gain_meter(gain_m*victim.get_value_scale())

var sleep_gain:float=0.5

func _physics_process(delta):
	if ball.freezed:
		return
	
	meter_manager.gain_meter(10*delta)
	if meter_manager.meter>=meter_manager.max_meter:
		flash()
		meter_manager.clear_meter()
	if flashing>0.0:
		flashing-=delta
		for i in vision_area.get_overlapping_bodies():
			if i is BallBodyBase:
				
				if i.is_in_group("AntiInteract"):
					continue
				if i.team!=ball.team and !slept.has(i):
					##If our status effect can't apply
					if StatusEffectManager.set_effect(i,"SLEEPING",sleep_strength)==null:
						continue
					slept.append(i)
					
					sleep_amount+=sleep_gain*i.get_value_scale()
					sleep_text()
	
	var dir = Global.dir_closest_ball(ball)
	if dir == Vector2.ZERO:
		dir = Vector2.RIGHT.rotated(rotater.rotation)
	vision_rotater.rotation=lerp_angle(vision_rotater.rotation,dir.angle(),0.045)
