extends BehaviourScript

var exploded=false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	%HealthManager.zero_health.connect(explode)
	%AnimationPlayer.play("Idle")
	super()

func beep():
	SoundQueue.play("res://Sounds/c4-beep_D_minor.wav")
func explode():
	$"../Visuals/HealthLabel".visible=false
	if exploded:
		return
	SoundQueue.play("res://Balls/Fighters/Orwyn/Spells/atmospheric-fx-wind-up.wav")
	exploded=true
	%AnimationPlayer.play("Boom")
	await %AnimationPlayer.animation_finished
	%DangerZone.detect_tick()
	await get_tree().process_frame
	%Boom2.emitting=true
	SoundQueue.play("res://Balls/Fighters/Orwyn/Spells/16-bit-explosion_C_major.wav")
	sc.set_base_stat("Ball.freeze_physics",true)
	sc.set_base_stat("Ball.ball_collide",false)
	sc.set_base_stat("Ball.wall_collide",false)
	$"../Visuals".visible=false
	%GPUParticles2D.visible=false
	await delay(1)
	ball.destruction()
	
func _process(delta: float) -> void:
	%GPUParticles2D.amount_ratio = pow(1.0-%HealthManager.health_scale(),1.7)
	if exploded:
		%AnimationPlayer.speed_scale=1
	else:
		%AnimationPlayer.speed_scale = 1 + 8 * pow(1.0-%HealthManager.health_scale(),2)

func pause():
	HitstopManager.set_histop(2)
	
	
