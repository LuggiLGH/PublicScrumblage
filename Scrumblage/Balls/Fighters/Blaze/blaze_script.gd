extends BehaviourScript

@onready var flame_area = $"../FlameArea"
var b_cd=0.0
var cooldown = 0.5

func _ready():
	super()
	EventManager._successfully_damaged_.connect(hit)
	

func hit(data):
	var attacker = data.get("ATTACKER",null)
	var victim = data.get("VICTIM",null)
	var id = data.get("ID",null)
	if id=="STATUS_BURNING":
		StatusEffectManager.set_effect(ball,"HEALING",1)
		
	if victim.team!=ball.team:
		StatusEffectManager.set_effect(victim,"BURNING",1,{"TEAM":ball.team_id})

func _physics_process(delta):
	if HitstopManager.hitstopped:
		return
		
	b_cd+=delta
	
	if b_cd>cooldown:
		burn()
		b_cd=0.0

	
	
	
	#
	#flame_area.modulate.a=0.9
	#var tween = create_tween()
	#tween.tween_property(flame_area,"modulate:a",0.35,0.2)
	#
	#var tween2 = create_tween()
	#tween2.tween_property(flame_area,"scale",Vector2(1,1)*1.1,0.06)
	#tween2.tween_property(flame_area,"scale",Vector2(1,1),0.14)
	#
	#var burned = flame_area.get_overlapping_bodies()
	#for i in burned:
		#burn_hit(i)
#
#func burn_hit(body):
	#if body.team==ball.team :
		#return
		#
	#var dir = (ball.global_position.direction_to(body.global_position)).normalized()
#
	#var data_dict={"DAMAGE":1,
		#"ATTACKER":ball,
		#"VICTIM":body,
		#"KNOCKBACK":120,
		#"DIRECTION":dir,
		#"SELF_KNOCKBACK":0.0,
		#"CRIT_CHANCE":0.0,
		#"CRIT_MULTIPLIER":0.0,
		#"TYPE":"Area",
		#"ID":"BURNAREA",
		#"HITSTOP_OVERRIDE":0.05}
		#
	#EventManager.hit.emit(data_dict)
	#
