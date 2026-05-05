extends BehaviourScript
@onready var hit_processor = $"../HitProcessor"
@onready var fire_hitbox = $"../FireHitbox"
@export var projname = ""

signal connected

var fb_dmg=5
var bullet_res = load("res://Balls/Fighters/Literal Tank/LTankBulletShards.tscn")
var bullet2_res = load("res://Balls/Fighters/Literal Tank/LTankBullet2.tscn")
var ballowner: Node

func _ready():
	super()
	if projname != "canon":
		ball.set_wall_collide(false)
		ball.bounce_wall.connect(bounced.unbind(1))
	
var bounce_count=0

func bounced():
	bounce_count-=1
	if bounce_count<=0 && projname != "canon":
		ball.set_wall_collide(false)

var timer = 0
var vel = Vector2()

func _physics_process(delta):
	if !HitstopManager.hitstopped:
		timer += 1
		if projname == "canon":
			ball.velocity -= 8
			if timer == 81:
				%Trail.emitting = false
			if timer == 90:
				%sfxFire3.playing = true
				%Explosion.emitting = true
			if timer == 92:
				sc.set_base_stat("Hitbox.active",false)
				$"../FireHitbox/Sprite2D".visible = false
				sc.set_base_stat("Hitbox2.active",true)
			if timer == 100:
				sc.set_base_stat("Hitbox2.active",false)
			if timer >= 160:
				delete()
		else:
			if timer > 130:
				delete()
			if projname == "sh" && timer > 15 && timer < 80:
				timer = 80
				sc.set_base_stat("Hitbox.active",true)
			if timer > 80:
				%BulletTrail.emitting = false
				%Sprite2D.modulate.a = max(0.0,(40 - (timer - 80))/40.0)
			if is_instance_valid(%Sprite2D):
				%Sprite2D.visible = true
			vel = ball.get_velocity()
			if timer == 1 && projname == "bl":
				ball.set_velocity(Vector2(vel.x + randi_range(-280,280),vel.y + randi_range(-280,2*80)))
			var moveangle = rad_to_deg(vel.angle())
			ball.rotation_degrees = moveangle + 90
	
	
func hit_process(data):
	var fireball_meter:float=40
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var critted = data["CRIT"]
	
	if attacker==ball:
		if projname != "canon":
			timer = 80
			if projname == "bl":
				spawn_thing(bullet_res)
				#spawn_thing(bullet_res)
			spawn_thing(bullet_res)
			%sfxFire2.playing = true
		else:
			if timer < 80:
				%sfxFire2.playing = true
				timer = 80
			if timer >= 92:
				spawn_thing(bullet_res)
				spawn_thing(bullet_res)
				spawn_thing(bullet_res)
				spawn_thing(bullet_res)
		#if !victim.is_in_group("Main"):
			#connected.emit(fireball_meter*Global.ALT_SCALE)
			#return
		#connected.emit(fireball_meter)
		

func delete():
	ball.queue_free()
