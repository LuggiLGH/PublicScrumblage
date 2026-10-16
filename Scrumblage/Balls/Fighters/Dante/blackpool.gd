extends BehaviourScript
@onready var blackpool = $"../Blackpool"

@onready var dante_shadow = $"../Blackpool/DanteShadow"
var duration = 3.0
var timer = 0.0
@export var area:Area2D
var base_scale

func _ready():
	super()
	base_scale=dante_shadow.scale
	blackpool.scale=0.5*Vector2(1,1)
	if ball.skin=="Summer":
		$Blackpool/DanteShadow.texture=load("res://Balls/Fighters/Dante/Summer_DanteShadow.png")
	elif ball.skin=="Halloween":
		$"../Blackpool/DanteShadow".texture=null
		%Hallow.visible=true
		blackpool.texture = load("res://Balls/Fighters/Dante/Halloween/Summer_DanteMain.png")
		blackpool.self_modulate=Color(1.0, 1.0, 1.0, 1.0)
		var tween = create_tween()
		tween.tween_property(blackpool,"rotation_degrees",360,0.7)
		tween.tween_property(blackpool,"self_modulate",Color(0.0, 0.0, 0.0, 1.0),0.7)
		
	var tween = create_tween()
	tween.tween_property(blackpool,"scale",Vector2(max_scale,max_scale),0.7)
	tween.set_ease(Tween.EASE_IN_OUT)
	%Loop.trigger.connect(damage)
	await tween.finished
	spawning=false


var min_scale = 0.01
var max_scale = 1.3
func _physics_process(delta):
	if HitstopManager.hitstopped or destroying or spawning:
		return
	
	timer += delta
	
	if timer > duration:
		destroy()
		return
	
	var t = timer / duration
	var eased_t = t * t
	
	var scale_value = lerp(max_scale, min_scale, eased_t)
	blackpool.scale = Vector2.ONE * scale_value

func damage():
	var bodies = area.get_overlapping_bodies()
	for i in bodies:
		if !i is BallBodyBase:
			continue
		if i.team != ball.team:
			if !creator_script.log_entity.has(i):
				creator_script.log_entity.append(i)
				

var spawning=true
var destroying=false

func destroy():
	destroying=true
	
	queue_free()

func _process(delta):
	dante_shadow.scale = base_scale/blackpool.scale
	dante_shadow.global_position=ball.creator_ball.global_position
