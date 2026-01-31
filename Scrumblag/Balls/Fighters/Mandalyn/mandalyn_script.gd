extends Node
@onready var ball = $".."
@onready var meter_manager = $"../MeterManager"
@onready var health_manager = $"../HealthManager"
@onready var fist_ball = $"../FistBall/FistBall"
@onready var weapon_hitbox = $"../Rotater/WeaponHolder/WeaponHitbox"

var stacks:int=1
var fist_active=false
var distance_check=false

func _ready():
	ball.set_team.connect(align_team)
	ball.bounce.connect(gain)
	meter_manager.meter_full.connect(fist)
	EventManager._successfully_damaged_.connect(hit_increase)
	$"../ContactDamager".ignore_list.append(fist_ball)
	EventManager.critter.connect(crit_effect)
	$"../FistBall/FistBall/WeaponHitbox".ignore_list.append(ball)
	await get_tree().process_frame
	deactivate_fist()

func align_team(tname):
	fist_ball.add_team(tname)

func crit_effect(critter:BallBodyBase):
	if critter==ball:
		increase_stack()
	
func gain():
	meter_manager.gain_meter(15)
	
func hit_increase(a,d,type):
	if a==ball and type=="WEAPON" and fist_active==false:
		increase_stack()
	if a==fist_ball:
		decrease_stack()

func increase_stack():
	if stacks>=10:
		return
		
	#meter_manager.lose_meter(30)
	stacks+=1
	update_scale()
	$"../Rotater/WeaponHolder/WeaponHitbox/WeaponVisual/Weapon/Count".text=str(int(stacks))
	$"../FistBall/FistBall/Visuals/Default/Count".text=str(stacks*2)
	
func decrease_stack():
	return
	stacks=int(max(0,ceil(stacks-1)))
	update_scale()
	$"../Rotater/WeaponHolder/WeaponHitbox/WeaponVisual/Weapon/Count".text=str(int(stacks))
	$"../FistBall/FistBall/Visuals/Default/Count".text=str(stacks)
	
	
func fist():
	if fist_active==false:
		activate_fist()
		
	

func activate_fist():
	#$"../FistBall/FistBall".set_collision_layer_value(5,false)
	#$"../FistBall/FistBall".set_collision_mask_value(5,false)
	#$"../ContactDamager".enabled=true
	update_scale()
	var velo=540.0+stacks*15
	
	var group = get_tree().get_nodes_in_group("Balls")
	group.erase(ball)
	var dir = Vector2.RIGHT.rotated($"../Rotater".rotation)
	
	if !group.size()==0:
		var closest=group.front()
		if group.size()>=1:
				
			for i in group:
				if i.team!=ball.team and i!=closest and i.global_position.distance_to(closest.global_position)<ball.global_position.distance_to(closest.global_position):
					closest=i
					
		var future_pos = closest.global_position+closest.get_velocity()*0.15
		
		dir = ball.global_position.direction_to(future_pos)
	

	fist_ball.global_position=ball.global_position
	fist_ball.visible=true
	fist_active=true
	fist_ball.set_deferred("freeze",false)
	fist_ball.set_velocity(dir*velo)
	
	$"../FistBall/FistBall/CollisionShape2D".set_deferred("disabled",false)
	
	$"../Rotater/WeaponHolder/WeaponHitbox/CollisionShape2D2".set_deferred("disabled",true)
	$"../Rotater".visible=false
	$"../FistBall/FistBall/Visuals/Default".visible=true
	
	distance_check=false
	
	
	while fist_ball.global_position.distance_to(ball.global_position) <= 65.0:
		await get_tree().process_frame
	distance_check=true
	#$"../FistBall/FistBall".set_collision_layer_value(5,true)
	#$"../FistBall/FistBall".set_collision_mask_value(5,true)
	
func scale_val():
	return min(1.65,1+0.65*(stacks/10.0))

func update_scale():
	$"../Rotater/WeaponHolder/WeaponHitbox/HitFlipper".damage=max(int(stacks),1)
	$"../Rotater".rotation_rate=3.0-1.5*(stacks/10.0)
	
	var velo=500.0+stacks*25
	$"../FistBall/FistBall/WeaponHitbox/HitFlipper".damage=max(int(stacks*2),1)
	$"../FistBall/FistBall/WeaponHitbox/HitFlipper".knockback=300+stacks*15
	fist_ball.velocity=velo
	
	$"../Rotater/WeaponHolder/WeaponHitbox/WeaponVisual/Weapon".scale = Vector2(0.46,0.46)*scale_val()
	$"../FistBall/FistBall/Visuals".scale=Vector2(1,1)*scale_val()
	$"../FistBall/FistBall/CollisionShape2D".scale=Vector2(1,1)*scale_val()
	$"../FistBall/FistBall/WeaponHitbox".scale=Vector2(1,1)*scale_val()
	
	$"../Rotater/WeaponHolder".scale=Vector2(1,1)*scale_val()
	
func deactivate_fist():
	update_scale()
	#$"../ContactDamager".enabled=false
	var dir = ball.global_position.direction_to(fist_ball.global_position)
	
	fist_ball.set_deferred("freeze",true)
	fist_ball.set_deferred("global_position",Vector2(9999,9999))
	#fist_ball.visible=false
	fist_active=false
	fist_ball.velocity=0
	fist_ball.set_velocity(Vector2(0,1))
	$"../FistBall/FistBall/CollisionShape2D".set_deferred("disabled",true)

	$"../Rotater".visible=true
	$"../Rotater".rotation=dir.angle()
	$"../Rotater/WeaponHolder/WeaponHitbox/CollisionShape2D2".set_deferred("disabled",false)
	meter_manager.clear_meter()
	
	
	
	
	
	


func _on_weapon_hitbox_body_entered(body):
	
	if body==ball and distance_check==true:
		deactivate_fist()
	pass # Replace with function body.
