extends BehaviourScript

@onready var looper: Node = $Looper
@onready var proj_loop: Node = %ProjLoop
const EYE_PROJ = preload("uid://ei6rrh1mgu1y")
var jumping:bool=false
var target_jump_location:Vector2
func _ready() -> void:
	super()
	looper.trigger.connect(steal_prox)
	%ShootLooper.trigger.connect(emit_projectiles)
	%JumpLoop.trigger.connect(jump)
	
	
func jump():
	jumping=true
	SoundQueue.play("res://Balls/Fighters/Pootis/deep_jump.wav",0.5,1)
	ball.add_to_group("Invisible")
	sc.set_base_stat("HitProcessor.immune",true)
	sc.set_base_stat("Ball.ball_collide",false)
	sc.set_base_stat("Ball.wall_collide",false)
	sc.set_base_stat("Ball.collision_disabled",true)
	sc.set_base_stat("Ball.freeze",true)
	%AnimationPlayer.play("Jump")
	
	target_jump_location=Global.get_random_position_in_arena(ball.global_position)

func land():
	
	SoundQueue.play("res://Sounds/heavy_bounce.wav",0.5,1.1)
	for i in %DangerZone.get_overlapping_bodies():
		if i.team == ball.team:
			continue
		var data_dict={"DAMAGE":12,
			"ATTACKER":ball,
			"VICTIM":i,
			"CRIT_CHANCE":1,
			"MUTE":false,
			"HITSTOP_SCALE":0.5}
		EventManager.hit.emit(data_dict)
	jumping=false
	ball.remove_from_group("Invisible")
	sc.set_base_stat("HitProcessor.immune",false)
	sc.set_base_stat("Ball.ball_collide",true)
	sc.set_base_stat("Ball.wall_collide",true)
	sc.set_base_stat("Ball.collision_disabled",false)
	sc.set_base_stat("Ball.freeze",false)

var cycle:bool=true

func _physics_process(delta: float) -> void:
	if jumping:
		ball.global_position = lerp(ball.global_position,target_jump_location,2*delta)
		
func emit_projectiles():
	if jumping:return
	if cycle:
		cycle=false
	else:
		cycle=true
	for i in 5:
		var proj = spawn_thing(EYE_PROJ)
		var val = 0 + i * 360/5.0
		if cycle:
			val += 360/10.0
		
		var dir = Vector2.RIGHT.rotated(val)
		proj.global_position += dir*200
		proj.set_velocity(dir*500)
		


func steal_prox():
	if jumping:return
	for i in %DangerZone.get_overlapping_bodies():
		if i.team == ball.team:
			continue
		var data_dict={"DAMAGE":0.5,
			"ATTACKER":ball,
			"VICTIM":i,
			"SFX":"res://Balls/Fighters/Howa/fire-hi-hat-vol-3-glitchy-hiss.wav",
			"TYPE":["AURA"],
			"MUTE":false,
			"HITSTOP_SCALE":0.0}
		EventManager.hit.emit(data_dict)
