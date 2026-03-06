extends BehaviourScript
const BALL_GINGY = preload("uid://dj8vatfn6fvpx")

var candy_list = []
var candy_res = preload("uid://tkc8pbh00p7g")
@onready var clash_bouncer = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/ClashBouncer"

@onready var rotater = $"../Rotater"
var magnistrength:float=0.0
@onready var health_manager = $"../HealthManager"
var health:int=20
@onready var meter_manager = $"../MeterManager"

@export var candygram :Area2D
var counter:float=0.0


func _ready():
	super()
	EventManager._successfully_damaged_.connect(on_hit)
	ball.tree_exiting.connect(clear_everything)
	health=health_manager.health
	await get_tree().process_frame
	candygram.reparent(ball.get_parent())
	candygram.collected.connect(check_spawn)
	clash_bouncer.clash.connect(parry_candy)
	meter_manager.meter_full.connect(jumpscare_flash)

func check_spawn(val):
	if val>=100.0:
		spawn_monster()
		
func spawn_monster():
	var gingy = BALL_GINGY.instantiate()
	
	var dir =Global.get_random_direction()
	gingy.global_position=candygram.global_position
	
	candy_list.append(gingy)
	ball.get_parent().call_deferred("add_child",gingy)
	gingy.prefreeze_l_velocity=1400*dir
	gingy.set_team(ball.team)
	gingy.tree_exiting.connect(clear_thing.bind(gingy))
	gingy.hitstop_effect(ball.freezed)
	await gingy.ready
	gingy.set_velocity(1400*dir)
	candygram.queue_free()
	
	
func clear_thing(property_name:String):
	set(property_name, null)
	
func on_hit(data):
	var victim = data["VICTIM"]
	var attacker = data["ATTACKER"]
	var type = data["TYPE"]
	var crit = data["CRIT"]
	
	if victim.is_in_group("AntiInteract"):
		return
	if ball == attacker:
		spawn_candy()
		if victim.is_in_group("Main"):
			spawn_candy()
		if crit:
			spawn_candy()

func parry_candy():
	spawn_candy()
@onready var texture_rect = $"../TextureRect"

func jumpscare_flash():
	SoundQueue.play("res://Sounds/rave-stab_C#_minor.wav")
	meter_manager.clear_meter()
	
	var list = get_tree().get_nodes_in_group("Main")
	list.append_array(get_tree().get_nodes_in_group("Minion"))
	list = Global.array_unique(list)
	
	for i in list:
		if i.team!=ball.team:
			StatusEffectManager.set_effect(i,"SPOOKED",3.5)
	texture_rect.modulate.a = 1.0
	await STimer.delay(0.15)
	var tween = create_tween()
	tween.tween_property(texture_rect, "modulate:a", 0.0, 0.1)
	
	
func spawn_candy():
	#var pos = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Weapon/Marker2D".global_position
	var pos = ball.global_position
	var clone:BallBodyBase = candy_res.instantiate()
	clone.global_position=pos
	
	clone.set_team(ball.team)
	candy_list.append(clone)
	clone.tree_exiting.connect(remove_clone.bind(clone))
	var dir = ball.global_position.direction_to(pos)
	dir = (Global.get_random_direction()).normalized()
	clone.set_velocity(1400*dir)
	ball.get_parent().call_deferred("add_child",clone)
	await ball.ready
	clone.hitstop_effect(ball.freezed)

func remove_clone(thing:BallBodyBase):
	candy_list.erase(thing)

func clear_everything():
	for i in candy_list:
		i.queue_free()
	
func _physics_process(delta):
	if HitstopManager.hitstopped:
		return
	meter_manager.gain_meter(4*delta)
	counter+=delta
	if counter>3.2:
		spawn_candy()
		counter=0.0
