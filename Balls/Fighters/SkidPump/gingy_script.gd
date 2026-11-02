extends BehaviourScript
var value:float=0.0
var gain :float= 3.5
signal collected
@onready var contact_damager = $"../ContactDamager"

func _ready():
	super()
	set_value(0.0)
@onready var silly = $"../Silly"

func set_value(val:float):
	value=val
	var growth = 1.0
	$"../Visuals".scale = Vector2(0.4,0.4) + Vector2(growth,growth)*ratio()
	silly.effect_offset=80+100*ratio()
	sc.set_base_stat("Ball.mass",1.0+1.0*ratio())
	$"../CollisionShape2D".shape.radius=147.0*0.4 + 147.0*growth*ratio()
	
	sc.set_base_stat("Ball.bounce_speed_boost",500 + int(300.0 * ratio()))
	sc.set_base_stat("Ball.bounce_speed_boost",400 + int(450.0 * ratio()))
	sc.set_base_stat("ContactDamager.contact_damage",2 + int(7.0 * ratio()))
	sc.set_base_stat("ContactDamager.knockback",100+int(300.0 * ratio()))
	sc.set_base_stat("ContactDamager.crit_chance",0.05+int(0.2 * ratio()))

	
	
func ratio():
	return (value/100.0)
	
func _on_candygram_body_entered(body):
	if body is BallBodyBase:
		if body.is_in_group("SPCandy"):
			set_value(value+gain)
			collected.emit(value)
			SoundQueue.play("res://Sounds/bite-fx.wav")
			body.queue_free()
