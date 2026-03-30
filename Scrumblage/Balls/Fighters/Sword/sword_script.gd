extends BehaviourScript
var stacks:int=1
func _ready():
	super()


func hit_process(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var type = data["TYPE"]
	

	if attacker==ball and type=="WEAPON" :
		increase_stack()


func increase_stack():
	
	#meter_manager.lose_meter(30)
	stacks+=1
	
	sc.set_base_stat("HitboxDamager.damage",stacks)
	damage_label.text="Damage: "+str(int(stacks))
	
	
	weapon_visual.modulate = Color.WHITE.lerp(Color.RED,min(1.0,stacks/20.0))
	
	
@onready var damage_label = $"../StatsUI/BallStatDisplay/BattleBar/DamageLabel"
@onready var weapon_visual = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual"
