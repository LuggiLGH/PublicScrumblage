extends BehaviourScript
@onready var meter_manager = $"../MeterManager"
@onready var weapon_hitbox = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox"
@onready var rotater = $"../Rotater"
@onready var hit_processor = $"../HitProcessor"
@onready var gain_hit: Node = $GainHit


var biggified:bool=false

func _ready():
	super()
	gain_hit.gained.connect(super_check)

func super_check(meter_value):
	if meter_value>=100 and !biggified:
		biggify()


func biggify():
	biggified=true
	sc.set_base_stat("Ball.velocity",400)
	sc.set_base_stat("Ball.bounce_speed_boost",300)
	sc.set_base_stat("HitboxDamager.damage",8)

func unbiggify():
	biggified=false
	sc.set_base_stat("Ball.velocity",650)
	sc.set_base_stat("Ball.bounce_speed_boost",400)
	sc.set_base_stat("HitboxDamager.damage",4)
	


func hit_process(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var dmg = data["DAMAGE"]
	var _id = data["ID"]
	
	if attacker==ball:
		if victim.is_in_group("AntiInteract"):
			return
	
func _physics_process(delta):
	if HitstopManager.hitstopped:
		return
	
	if biggified:
		meter_manager.lose_meter(15*delta)
		if meter_manager.meter<=0:
			unbiggify()
		var size_lerp :float= lerpf(ball.ball_scale,1.3,delta)
		sc.set_base_stat("Ball.ball_scale",size_lerp)
		sc.set_base_stat("WeaponHolder.scale",size_lerp*Vector2(1,1))
	else:
		
		var size_lerp :float= lerpf(ball.ball_scale,1,delta)
		sc.set_base_stat("Ball.ball_scale",size_lerp)
		sc.set_base_stat("WeaponHolder.scale",size_lerp*Vector2(1,1))
		
	
