extends BehaviourScript
signal connected

@onready var hitbox_damager: HitboxDamager = $"../Visuals/BulletHitbox/HitboxDamager"
@onready var rotater = $"../Rotater"

const BODY_SEGMENT = preload("uid://bd2ntjcf2i28v")

var dl_dmg : int = 3
var meter_gain : float = 5.0
var set_dragon_dmg : bool = false
var speed : float = 300

var bounceTimer : float = 2.0

var install : bool = false
var turning : bool = true

var bounce_tick : bool = true
var bounce_tick_controller = false:
	get:
		return bounce_tick
	set(value):
		bounce_tick = value
		#print(value) 
		#critController.emit(value) # emits when aggromode is true

var segment_amount : int = 4
var segment_array : Array = []

func _ready():
	super()
	await delay(0.1)
	if install:
		sc.set_base_stat("HitboxDamager.damage", 4)
	for i in range(segment_amount):
		# spawn body segment
		await get_tree().physics_frame
		SoundQueue.play("res://Balls/Fighters/Hones/Hones_End/dragons/flame/segment_spawn.ogg", 1.0, 0.5)
		var newSegment = BODY_SEGMENT.instantiate()
		newSegment.set_up_ball(ball)
		segment_array.append(newSegment)
		newSegment.z_index = -2
		if i == 0:
			newSegment.target = ball
		else:
			newSegment.target = segment_array[i - 1]
		if i == segment_amount - 1:
			newSegment.tail = true
		add_child(newSegment)
		await delay(0.5)
	turning = false
	await delay(2)
	delete()

func _physics_process(delta):
	if turning:
		var dir = Vector2.RIGHT.rotated(rotater.rotation)
		ball.set_velocity(speed * dir)
		speed += 10
	for i in segment_array:
		i.move_segment()

func hit_process(data):
	if (!set_dragon_dmg && !install):
		dl_dmg = randi_range(1, 8)
		if (!is_instance_valid(ball)):
			return
		sc.set_base_stat("HitboxDamager.damage", dl_dmg)
		set_dragon_dmg = true
	var attacker = data["ATTACKER"]
	var victim = data["VICTIM"]
	if victim.is_in_group("AntiInteract"):
		return
	if attacker == ball:
		#print(attacker)
		StatusEffectManager.set_effect(ball,victim,"BURNING", 1, {"SOURCE":attacker})
		connected.emit(meter_gain*victim.get_value_scale(), victim)
	set_dragon_dmg = false

func delete():
	ball.queue_free()
