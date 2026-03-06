extends BehaviourScript
@onready var meter_manager = $"../MeterManager"
@onready var hitbox_damager = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/HitboxDamager"
@onready var health_manager = $"../HealthManager"
@onready var hit_processor = $"../HitProcessor"

var windup:float=0.0
var windup_rate:float=10
var jump_cooldown :float= 0.0
var jump_gain :float=35
var thruster_a_d:float=1.6
var thrust_cost=33
var crushed


func _ready():
	super()
	EventManager._successfully_damaged_.connect(hitted)
	meter_manager.set_meter(100)
	ball.bounce.connect(gain_windup)
	hit_processor.damaged.connect(slow_down.unbind(1))
	health_manager.health_lost.connect(check_crush)
	#$"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/ClashBouncer".clash.connect(gain_windup)
	
func check_crush(val):
	if val<=20:
		crush()
		
		
func slow_down(dmg):
	if jump_cooldown<=0.0:
		windup=max(0,windup-dmg*5)

func gain_windup():
	
	windup+=min(100.0,windup_rate)
	
func scale_val():
	return pow(min(1.0,float(windup)/float(100.0)),1.65)

func windup_scaling():
	sc.set_base_stat("Ball.velocity",700+300.0*scale_val())
	sc.set_base_stat("Rotater.rotation_rate",4.5+12.0*scale_val())
	sc.set_base_stat("HitboxDamager.damage",3+9.0*scale_val())
	sc.set_base_stat("HitboxDamager.crit",0.005+0.02*scale_val())

func _physics_process(delta):
	if HitstopManager.hitstopped:
		return
	windup_scaling()
	if crushed:
		windup=max(windup,35)
		meter_manager.meter=100
		jump_cooldown+=delta*2
		
	jump_cooldown+=delta
	if jump_cooldown>=7.0 and meter_manager.meter>=thrust_cost:
		jump_cooldown=0.0
		meter_manager.lose_meter(thrust_cost)
		jump()
	
	if thruster_duration>0.0:
		
		windup=min(100,windup+jump_gain*delta)
		thruster_duration-=delta
		
	
		var dir = Global.dir_closest_ball(ball)
		if dir == Vector2.ZERO:
			return
			
		$"../ThrusterPivot".rotation = dir.angle()
		ball.add_velocity(dir*60)
		if thruster_duration<=0.0:
			
			$"../Rotater".aiming=false
		
var thruster_duration=0.0
func jump():
	$"../Rotater".aiming=true
	thruster_duration=thruster_a_d
	var dir = Global.dir_closest_ball(ball)
	if dir == Vector2.ZERO:
		return
	
	ball.set_velocity(dir*(ball.get_velocity().length()))
	$"../ThrusterPivot/Thruster".modulate.a=1.0
	var tween=create_tween()
	tween.bind_node($"../ThrusterPivot/Thruster")
	tween.set_ease(Tween.EASE_IN)
	tween.tween_property($"../ThrusterPivot/Thruster","modulate:a",0.0,thruster_a_d)

func hitted(data):
	var attacker = data.get("ATTACKER",null)
	var victim = data.get("VICTIM",null)
	var id = data.get("ID",null)
	var crit = data.get("CRIT",false)
	
	if victim.is_in_group("AntiInteract"):
		return
	if attacker==ball:
		if victim.is_in_group("Main"):
			windup=0.0
		else:
			windup=windup*0.6
	
func crush():
	if crushed:
		return
	HitstopManager.set_histop(0.5)
	ball.modulate = Color()
	crushed=true
	sc.set_base_stat("HitProcessor.damage_scale",0.5)
