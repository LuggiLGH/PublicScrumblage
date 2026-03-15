extends BehaviourScript
@onready var hit_processor = $"../HitProcessor"
@onready var fire_hitbox = $"../FireHitbox"
signal connected
var fb_dmg=5

func _ready():
	super()
	EventManager._successfully_damaged_.connect(hit_check)
	ball.bounce_wall.connect(bounced.unbind(1))
	
var bounce_count=3
func bounced():
	bounce_count-=1
	if bounce_count<=0:
		
		ball.set_collision_mask_value(1,false)
func hit_check(data):
	var fireball_meter:float=50
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var critted = data["CRIT"]
	if attacker==ball:
		if !critted:
			StatusEffectManager.set_effect(victim,"BURNING",fb_dmg)
		else:
			StatusEffectManager.set_effect(victim,"BURNING",fb_dmg*2)
		delete()
		if !victim.is_in_group("Main"):
			connected.emit(fireball_meter*Global.ALT_SCALE)
			return
		connected.emit(fireball_meter)
		

func delete():
	ball.queue_free()
