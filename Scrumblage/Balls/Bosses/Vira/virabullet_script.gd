extends BehaviourScript
@onready var hitbox = $"../Scaler/BulletHitbox"
@onready var hit_gain: Node = $HitGain

signal connected
var fb_dmg=2
var meter_gain :float = 6.5
func _ready():
	super()

		
func hit_process(data):
	var attacker=data["ATTACKER"]
	if attacker==ball:
		SoundQueue.play("res://Balls/Bosses/Vira/viraSFX/VIRA_BULLETIMPACT.wav",1,0.7)
		delete()

func delete():
	ball.queue_free()
