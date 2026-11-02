extends BehaviourScript
var stacks:int=1
func _ready():
	super()
	if ball.skin=="Default":
		$"../Visuals2/Default/Default".modulate=Color("FF6665")
		$"../StatsUI/BallStatDisplay/Box/BattleBar/Icon".modulate=Color("FF6665")
	elif ball.skin=="Halloween":
		$"../Visuals2/Default/Default".modulate=Color("4677ff")
		$"../StatsUI/BallStatDisplay/Box/BattleBar/Icon".modulate=Color("4677ff")

func _process(delta: float) -> void:
	$"../Visuals2/HealthLabel2".text=$"../Visuals2/HealthLabel".text

func hit_process(data):
	var attacker=data["ATTACKER"]
	var type = data["TYPE"]
	

	if attacker==ball and type.has("WEAPON"):
		increase_stack()


func increase_stack():
	
	#meter_manager.lose_meter(30)
	stacks+=1
	
	sc.set_base_stat("HitboxDamager.damage",stacks)
	%DamageLabel.text="Damage: "+str(int(stacks))
	
	
	weapon_visual.modulate = Color.WHITE.lerp(Color.RED,min(1.0,stacks/16.0))
	
	
@onready var damage_label = $"../StatsUI/BallStatDisplay/BattleBar/DamageLabel"
@onready var weapon_visual = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual"
