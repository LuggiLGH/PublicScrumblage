extends Area2D
class_name Hitbox
signal hit_weapon
signal hit_ball
signal hit_projectile
signal hit_hitbox_emit
signal hit_ball_emit

var ignore_list=[]
var ignore_tick={}

@export var ball:BallBodyBase
var stat_controller:StatController

##Use to prevent multihit grazing
@export var tick_wait:int=6
@export var type:String = "WEAPON"
@export var id:String = ""

@onready var collision_list = []
@export var sync_stats:bool=true

func _ready():
	for i in get_children():
		if i.name.begins_with("CollisionShape2D"):
			collision_list.append(i)
	ignore_list.append(ball)
	if !sync_stats:
		return
	stat_controller=ball.stat_controller
	stat_controller.stat_changed.connect(update_stats)
	stat_controller.set_base_stat("Hitbox.monitoring",monitoring)
	stat_controller.set_base_stat("Hitbox.monitorable",monitorable)

	stat_controller.set_base_stat("Hitbox.collision_disabled",collision_list[0].disabled)
	stat_controller.set_base_stat("Hitbox.collision_scale",collision_list[0].scale)

func update_stats(stat_name,new_val):
	match stat_name:
		"Hitbox.monitoring":
			set_deferred("monitoring",new_val)
		"Hitbox.monitorable":
			set_deferred("monitorable",new_val)
		"Hitbox.collision_disabled":
			for collision in collision_list:
				collision.set_deferred("disabled",new_val)
		"Hitbox.collision_scale":
			for collision in collision_list:
				collision.set_deferred("scale",new_val)
			
func _physics_process(delta):
	if ball.freezed:
		return
	for i in ignore_tick.keys():
		ignore_tick[i]=ignore_tick[i]-1
		if ignore_tick[i]<=0:
			ignore_tick.erase(i)

func _on_area_entered(area):
	if area is Hitbox and !ignore_tick.keys().has(area) and !ignore_list.has(area):
		if area.type=="WEAPON":
			ignore_tick[area]=tick_wait
			hit_weapon.emit(area)
			hit_hitbox_emit.emit(area)
			
		if area.type=="PROJECTILE":
			ignore_tick[area]=tick_wait
			hit_projectile.emit(area)
			hit_hitbox_emit.emit(area)

func _on_body_entered(body):
	if body is BallBodyBase and body!=ball and !ignore_tick.keys().has(body)and !ignore_list.has(body):
		ignore_tick[body]=tick_wait
		hit_ball.emit(body)
		hit_ball_emit.emit()

func _on_body_exited(body):
	ignore_tick[body]=tick_wait
	
