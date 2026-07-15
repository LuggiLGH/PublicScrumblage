extends BallBodyBase
@onready var blackpool = $Blackpool

@onready var dante_shadow = $Blackpool/DanteShadow
var ball:BallBodyBase
var duration = 3.0
var timer = 0.0
@export var area:Area2D
var base_scale

func _ready():
	base_scale=dante_shadow.scale
	blackpool.scale=0.5*Vector2(1,1)
	if ball.skin=="Summer":
		$Blackpool/DanteShadow.texture=load("res://Balls/Fighters/Dante/Summer_DanteShadow.png")
	var tween = create_tween()
	tween.tween_property(blackpool,"scale",Vector2(max_scale,max_scale),0.7)
	tween.set_ease(Tween.EASE_IN_OUT)
	$Loop.trigger.connect(damage)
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
			#EventManager.hit.emit({"VICTIM":i,"TYPE":"AREA","DAMAGE":1,"HITSTOP_SCALE":0.01,"SFX":"res://Sounds/lighter.wav",
	#})
			StatusEffectManager.set_effect(ball,i,"SHATTER",1)




var spawning=true
var destroying=false
func destroy():
	destroying=true
	
	queue_free()

func _process(delta):
	dante_shadow.scale = base_scale/blackpool.scale
	dante_shadow.global_position=ball.global_position
