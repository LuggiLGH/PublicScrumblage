extends Area2D
class_name Hitbox
signal hit_weapon
signal hit_ball
signal hit_projectile
signal hit_emit


var ignore_list=[]
var ignore_tick={}

@export var ball:BallBodyBase

##Use to prevent multihit grazing
@export var tick_wait=4.0

@export var type:types = types.WEAPON

enum types{ WEAPON , PROJECTILE }

func _ready():
	ignore_list.append(ball)

func _physics_process(delta):
	if ball.freezed:
		return
	for i in ignore_tick.keys():
		ignore_tick[i]=ignore_tick[i]-1
		if ignore_tick[i]<=0:
			ignore_tick.erase(i)

func _on_area_entered(area):
	if area is Hitbox and !ignore_tick.keys().has(area) and !ignore_list.has(area):
		if area.type==types.WEAPON:
			ignore_tick[area]=tick_wait
			hit_weapon.emit(area)
			hit_emit.emit()
			
		if area.type==types.PROJECTILE:
			ignore_tick[area]=tick_wait
			hit_projectile.emit(area)
			hit_emit.emit()

func _on_body_entered(body):
	if body is BallBodyBase and body!=ball and !ignore_tick.keys().has(body)and !ignore_list.has(body):
		ignore_tick[body]=tick_wait
		hit_ball.emit(body)
		hit_emit.emit()

func _on_body_exited(body):
	ignore_tick[body]=tick_wait
	
