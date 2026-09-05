extends "res://Balls/Fighters/Okina/okina_script.gd"
@onready var hit_processor: HitProcessor = $"../HitProcessor"

# soul okina can't clash and does half the damage
# soul okina appears when the meter fills up after the first portal spawn
@onready var weapon_2: Sprite2D = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox/WeaponVisual/Weapon2"
const SUPER_OKINA_PORTAL = preload("uid://cv1raailtldmw")
const BXTRA_SOUL_OKINA = preload("uid://0ik0ktb8llj5")
var first_portal : bool = true
var soulkina_spawned : bool = false

signal trigger_soul_swing

func _ready():
	super()
	weapon_2.modulate.a = 0.0

func take_dmg(data):
	var attacker = data["ATTACKER"]
	var dmg = data["DAMAGE"]
	
	
	var data_dict={"DAMAGE": dmg,
				"ATTACKER":attacker,
				"VICTIM": ball,
				"TYPE": data["TYPE"],
				"SFX":""}
	EventManager.hit.emit(data_dict)

func swing():
	super()
	weapon_2.modulate.a = 1.0
	await delay(0.5)
	trigger_soul_swing.emit()
	await delay(1.5)
	
	var star_fade_tween : Tween
	if star_fade_tween:
		star_fade_tween.kill()
	star_fade_tween = create_tween()
	star_fade_tween.tween_property(weapon_2, "modulate:a", 0.0, 1.0).set_trans(Tween.TRANS_CUBIC)

func _physics_process(delta):
	super(delta)
	#weapon_2.modulate.a = swing_scale()

func portal():
	meter_manager.clear_meter()
	var thing : BallBodyBase

	if first_portal:
		if !soulkina_spawned:
			await get_tree().physics_frame
			soulkina_spawned = true
			EventManager.special_move(ball, null, "res://Balls/Fighters/Okina/sup_form/SFX/soulkina_spawn.ogg")
			thing = spawn_thing(BXTRA_SOUL_OKINA)
			#var SO_hit = thing.get_node("HitProcessor")
			#SO_hit.hit_data_extend.connect(take_dmg)
			var SO_script = thing.get_node("OkinaScript")
			SO_script.okina = ball
			trigger_soul_swing.connect(Callable(SO_script, "swing"))
		else:
			thing = spawn_thing(SUPER_OKINA_PORTAL)
	else:
		thing = spawn_thing(SUPER_OKINA_PORTAL)


	update_lists()
	thing.behaviour_script.okina=ball
	
	thing.set_velocity(Global.get_random_direction()*500)
