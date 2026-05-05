extends BehaviourScript
@onready var hit_processor = $"../HitProcessor"
@onready var fire_hitbox = $"../FireHitbox"
signal connected
var fb_dmg=5
var timer = 0

func _ready():
	super()
	ball.bounce_wall.connect(bounced.unbind(1))
	
var bounce_count=8

func _physics_process(delta):

	if !HitstopManager.hitstopped:
		timer += 1
		if timer == 1:
			ball.rotation_degrees = randi_range(0,360)
		ball.rotation_degrees += 4 + ball.velocity/40
		if ball.velocity > 0.0:
			ball.velocity = max(0, 1000 - timer*6)
		if timer > 200:
			%FireHitbox.scale.x -= 0.05
			%FireHitbox.scale.y -= 0.05
			$"../CollisionShape2D".scale.x -= 0.05
			$"../CollisionShape2D".scale.y -= 0.05
			
		if timer > 218:
			delete()
		
func bounced():
	bounce_count-=1
	if bounce_count<=0:
		ball.set_wall_collide(false)
		
		
func hit_process(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var critted = data["CRIT"]
	
	if attacker==ball:
		timer = 200 - 30
		%FireHitbox.scale = Vector2(1,1)
		$"../CollisionShape2D".scale = Vector2(1,1)
		pass
		#if !critted:
			#StatusEffectManager.set_effect(victim,"BURNING",fb_dmg,{"SOURCE":attacker})
		#else:
			#StatusEffectManager.set_effect(victim,"BURNING",fb_dmg*2,{"SOURCE":attacker})
		#delete()
		#if !victim.is_in_group("Main"):
			#connected.emit(fireball_meter*Global.ALT_SCALE)
			#return
		#connected.emit(fireball_meter)
		

func delete():
	ball.queue_free()


#extends BehaviourScript
#@onready var hit_processor = $"../HitProcessor"
#@onready var fire_hitbox = $"../FireHitbox"
#signal connected
#var fb_dmg=5
#var timer = 0
#
#func _ready():
	#super()
	#ball.bounce_wall.connect(bounced.unbind(1))
	#
#var bounce_count=8
#
#func _physics_process(delta):
#
	#if !HitstopManager.hitstopped:
		#timer += 1
		#if timer == 1:
			#ball.rotation_degrees = randi_range(0,360)
		#ball.rotation_degrees += 4 + ball.velocity/40
		#if ball.velocity > 0.0:
			#ball.velocity = max(0, 1000 - timer*6)
		#if timer > 200:
			#%FireHitbox.scale.x -= 0.05
			#%FireHitbox.scale.y -= 0.05
			#$"../CollisionShape2D".scale.x -= 0.05
			#$"../CollisionShape2D".scale.y -= 0.05
			#
		#if timer > 218:
			#delete()
		#
#func bounced():
	#bounce_count-=1
	#if bounce_count<=0:
		#ball.set_wall_collide(false)
		#
		#
#func hit_process(data):
	#var attacker=data["ATTACKER"]
	#var victim = data["VICTIM"]
	#var critted = data["CRIT"]
	#
	#if attacker==ball:
		#timer = 200 - 30
		#%FireHitbox.scale = Vector2(1,1)
		#$"../CollisionShape2D".scale = Vector2(1,1)
		#pass
		##if !critted:
			##StatusEffectManager.set_effect(victim,"BURNING",fb_dmg,{"SOURCE":attacker})
		##else:
			##StatusEffectManager.set_effect(victim,"BURNING",fb_dmg*2,{"SOURCE":attacker})
		##delete()
		##if !victim.is_in_group("Main"):
			##connected.emit(fireball_meter*Global.ALT_SCALE)
			##return
		##connected.emit(fireball_meter)
		#
#
#func delete():
	#ball.queue_free()
