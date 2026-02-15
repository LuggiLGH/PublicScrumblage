extends BehaviourScript
@onready var health_manager = $"../HealthManager"
@onready var vision_rotater = $"../VisionRotater"
@onready var vision_sprite = $"../VisionRotater/VisionSprite"
@onready var rotater = $"../Rotater"
@onready var hitbox = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox"
@onready var hitbox_damager = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/HitboxDamager"


func _ready():
	super()
	EventManager._successfully_damaged_.connect(hit_process)
	hitbox.hit_ball.connect(prehit)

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
		"CRIT_MULTIPLIER":2.0,
		"TYPE":hitbox.type,
		"ID":hitbox.id}
		
	EventManager.hit.emit(data_dict)
	hitbox_damager.hit.emit()
	

func flash():
	print("hi")
	vision_rotater.modulate.a=1.0
	var tween = create_tween()
	tween.tween_property(
		vision_rotater,
		"modulate:a",
		0.0,
		0.25
	)

func hit_process(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var critted = data["CRIT"]
	if health_manager.health>0:
		if attacker==ball:
			if critted and StatusEffectManager.get_effects(victim).has("SLEEPING"):
				StatusEffectManager.remove_status(victim,"SLEEPING")
			#StatusEffectManager.set_effect(victim,"SLEEPING",3)
			
var counter=0.0
func _physics_process(delta):
	if ball.freezed:
		return
		
	counter+=delta
	if counter>4.25:
		flash()
		counter=0.0
	
	var dir = Global.dir_closest_ball(ball)
	if dir == Vector2.ZERO:
		dir = Vector2.RIGHT.rotated(rotater.rotation)
	vision_rotater.rotation=lerp_angle(vision_rotater.rotation,dir.angle(),0.025)
