extends BehaviourScript
@onready var hitbox = $"../Scaler/BulletHitbox"
signal connected

var i_see_you:bool = false

var bounce_count = 2

func _ready():
	super()
	ball.bounce_wall.connect(bounced.unbind(1))
	
	if creator_script.target_marked:
		i_see_you = true

func bounced():
	bounce_count-=1
	if bounce_count<=0:
		ball.set_wall_collide(false)

var turn_speed=5
func _physics_process(delta: float) -> void:
	if i_see_you and %BulletHitbox:
		%BulletHitbox.anti_dodge = true
	
	if creator_script.target_marker.target_ball !=null:
		var target_ball = creator_script.target_marker.target_ball
		var current_dir = ball.get_velocity().normalized()
		var desired_dir = (target_ball.global_position - ball.global_position).normalized()
		
		var current_angle = current_dir.angle()
		var desired_angle = desired_dir.angle()
		var new_angle = lerp_angle(current_angle, desired_angle, turn_speed * delta)
		
		var new_dir = Vector2.RIGHT.rotated(new_angle)
		ball.set_velocity(new_dir * ball.get_velocity().length())
		print("REDIRECT")
		
func hit_process(data):
	var attacker=data["ATTACKER"]
	if attacker==ball:
		delete()

func delete():
	ball.queue_free()
