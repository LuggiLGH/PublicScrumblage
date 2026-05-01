extends BehaviourScript
@onready var danger_zone = $"../DangerZone"
@onready var counter_arms = $"../CounterArms"
@onready var counter_face = $"../Visuals/Counter"
@onready var meter_manager = $"../MeterManager"

var fb_dmg=1
var grappling:BallBodyBase=null
var countering=false

func _ready():
	super()
	

func hit_process(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var dmg = data["DAMAGE"]
	var id = data["ID"]
	if attacker==ball and meter_manager.is_full():
		danger_zone.area_check()
		$"../Boom/AnimationPlayer".play("Boom")
	
