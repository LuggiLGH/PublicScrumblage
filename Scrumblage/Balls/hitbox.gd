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

##Ticks to wait after hitting something for re-detection
@export var tick_wait:int=20
@export var type:String = "WEAPON"
@export var id:String = ""


var collision_list = []
@export var stat_name:String="Hitbox"

func _enter_tree():
	for i in get_children():
		if i.name.begins_with("CollisionShape2D"):
			collision_list.append(i)
	if ball!=null:
		ignore_list.append(ball)
		stat_controller=ball.stat_controller
		stat_controller.stat_changed.connect(update_stats)
		stat_controller.set_base_stat(stat_name+".monitoring",monitoring)
		stat_controller.set_base_stat(stat_name+".monitorable",monitorable)

		stat_controller.set_base_stat(stat_name+".collision_disabled",collision_list[0].disabled)
		stat_controller.set_base_stat(stat_name+".collision_scale",collision_list[0].scale)

func update_stats(stat_id,new_val):
	if stat_id == stat_name+".monitoring":
		set_deferred("monitoring",new_val)
	elif stat_id == stat_name+".monitorable":
		set_deferred("monitorable",new_val)
	elif stat_id == stat_name+".collision_disabled":
		for collision in collision_list:
			collision.set_deferred("disabled",new_val)
	elif stat_id == stat_name+".collision_scale":
		for collision in collision_list:
			collision.set_deferred("scale",new_val)
			
func _physics_process(delta):
	if HitstopManager.hitstopped:
		return
	
	var stuff = []
	if monitoring==true:
		for i in get_overlapping_areas():
			stuff.append(i)
			area_check(i)
			
		for i in get_overlapping_bodies():
			if body_check(i):
				stuff.append(i)
				
	
	
	for i in ignore_tick.keys():
		#if stuff.has(i):
			#continue
		ignore_tick[i]=ignore_tick[i]-1
		if ignore_tick[i]<=0:
			ignore_tick.erase(i)

func area_check(area):
	if area is Hitbox and !ignore_tick.keys().has(area) and !ignore_list.has(area):
		#if area.type=="WEAPON":
		ignore_tick[area]=tick_wait
		hit_weapon.emit(area)
		hit_hitbox_emit.emit(area)
			
		#if area.type=="PROJECTILE":
			#ignore_tick[area]=tick_wait
			#hit_projectile.emit(area)
			#hit_hitbox_emit.emit(area)

func body_check(body):
	if body is BallBodyBase and body!=ball:
		
		
		if ignore_tick.keys().has(body) or ignore_list.has(body):
			return
		
		if body.dodges(ball):
			ignore_tick[body]=Global.DODGE_DURATION
			return
	
		
		ignore_tick[body]=tick_wait
		hit_ball.emit(body)
		hit_ball_emit.emit()
		return true
	return false

func _on_body_exited(body):
	return
	ignore_tick[body]=tick_wait
	
func _on_area_entered(area):
	area_check(area)

func _on_body_entered(body):
	body_check(body)
