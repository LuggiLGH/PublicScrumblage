extends Node
class_name StatusEffect
var counter = 0
@export var have_icon :bool=false
@export var icon_effect = "res://Balls/Effects/Burning/Flame.png"
@export var have_bstat_effect:bool=false
@export var bstat_callable = "callable_name"

var baller:BallBodyBase

func _enter_tree():
	tree_exiting.connect(on_leave)
	
func set_counter(val):
	counter=val
	if have_icon:
		set_icon(icon_effect,counter)
	if have_bstat_effect:
		bstat_effect(bstat_callable,counter)
		

func on_leave():
	if have_icon:
		set_icon(icon_effect,-1)
		
	if have_bstat_effect:
		bstat_effect(bstat_callable,-1)
	

func update(value,data:Dictionary)->StatusEffect:
	counter=value
	return self

func set_icon(icon_path:String,value:int):
	if !get_tree():
		return
	var displayers = get_tree().get_nodes_in_group("STATUS_DISPLAY")
	for i in displayers:
		if i.get_ball()==baller:
			i.update(icon_path,value)

func bstat_effect(callable_str,value):
	if !get_tree():
		return
	var bstats = get_tree().get_nodes_in_group("BStats")
	for i in bstats:
		if i.hit_processor.ball==baller:
			i.status_visual(callable_str,value)
			

func check_apply(ball)->bool:
	if ball.is_in_group("AntiStatus"):
		return false
	return true
	
	
func set_target(ball,value,data):
	baller=ball
	ball.tree_exiting.connect(queue_free)

func delete():
	queue_free()
