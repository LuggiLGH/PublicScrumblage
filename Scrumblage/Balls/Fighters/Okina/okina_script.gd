extends BehaviourScript
@onready var rotater:Rotater = $"../Rotater"
@onready var meter_manager = $"../MeterManager"
@onready var health_manager = $"../HealthManager"

var swingval :float= 8
var counter:float=0.0
var dmg:int=10
var knockbak_amount = 250
var swing_boost=1
var boost_amount=0.8
var alive=true
var drain_counter=0.0

func _ready():
	super()
	sc = ball.stat_controller
	health_manager.zero_health.connect(diecheck)
	EventManager._successfully_damaged_.connect(hit)
	await get_tree().physics_frame
	update_sword()
	
@onready var weapon_holder = $"../Rotater/WeaponHolder"

func hit(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var damage = data["DAMAGE"]
	if attacker==ball:
		if victim.is_in_group("AntiInteract"):
			return
		var mod=0.75
		if !victim.is_in_group("Main"):
			mod=Global.ALT_SCALE
		if alive:
			meter_manager.gain_meter(damage*mod)
			update_sword()

func update_sword():
	weapon_holder.scale=Vector2(1,1)*(0.3+(0.45*meter_scale()))
	dmg=8+(8*meter_manager.meter/float(meter_manager.max_meter))
	sc.set_base_stat("Ball.velocity",620-200*meter_scale())
	sc.set_base_stat("HitboxDamager.knockback",300+200*meter_scale())
	#sc.set_base_stat("Rotater.bounce_spin_boost",7-6.9*(meter_manager.meter/float(meter_manager.max_meter)))

func meter_scale():
	return (meter_manager.meter/float(meter_manager.max_meter))

func diecheck():
	if alive:
		
		alive=false
		health_manager.set_health(100)
		health_manager.defeat_when_0=true
		
		
		sc.set_base_stat("Ball.velocity",650)
		sc.set_base_stat("Mood.trigger_chance",0.5)
		swing_boost=boost_amount
		$"../Visuals".modulate=Color.GREEN

@onready var weapon = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Weapon"

func _physics_process(delta):
	var dmg_calc = max(1,int(dmg*pow(swing_scale(),1.2)))
	sc.set_base_stat("HitboxDamager.damage",dmg_calc)
	sc.set_base_stat("HitboxDamager.knockback",max(100,int(knockbak_amount*swing_scale())))
	sc.set_base_stat("HitboxDamager.crit_chance",0.12*pow(swing_scale(),1.2))
	
	sc.set_base_stat("ClashBouncer.projectile_deflect",dmg_calc>1)
	sc.set_base_stat("ClashBouncer.ignore_clash",dmg_calc>1)


	weapon.modulate = lerp(Color.WHITE,Color.RED,swing_scale())
	if ball.freezed==true:
		return
		
	meter_manager.gain_meter(0.65*delta)
	
	if !alive:
		drain_counter+=delta
		if drain_counter>0.08 and EventManager.round_ongoing:
			health_manager.decrease_health(1)
			drain_counter=0.0
	
	counter+=delta
	if counter>2+3*meter_scale() or (!alive and counter>1.75):
		rotater.set_a_velocity(-sign(rotater.get_a_velocity())*(swingval+swing_boost))
		counter=0.0
	
	
func swing_scale():
	return min(1.0,abs(rotater.get_a_velocity())/swingval)
