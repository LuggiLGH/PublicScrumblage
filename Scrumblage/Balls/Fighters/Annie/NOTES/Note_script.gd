extends BehaviourScript
@onready var note_node = $".."
@onready var hit_processor = $"../HitProcessor"
@onready var animation = $"../AnimationPlayer"
@onready var hitbox_damager = $"../NoteHitbox/FireballHitProjectile"

@onready var particle1 = $"../CPUParticles2D"
@onready var particle2 = $"../CPUParticles2D2"
@onready var particle3 = $"../CPUParticles2D3"

var annie = load("uid://c14gr1kww0tl3")

var note1 = load("res://Balls/Fighters/Annie/NOTES/musicnote1.png")
var note2 = load("res://Balls/Fighters/Annie/NOTES/musicnote2.png")

var note3 = load("res://Balls/Fighters/Annie/HALLOWEEN/musicnote1_halloween.png")
var note4 = load("res://Balls/Fighters/Annie/HALLOWEEN/musicnote2_halloween.png")

var note_spritelist1 = [
	note2, note1,
]

var note_spritelist2 = [
	note3, note4
]

func _ready():
	# When spawned, pick a random texture.
	super()
	check_the_fit()
	
	var rand_note
	rand_note = note_spritelist1.pick_random()
	%Sprite2D.texture = rand_note
	
	ball.bounce_wall.connect(bounced.unbind(1))
	print(bounce_count, " Ready")
	
# Bounce count is set to 5. When it hits a wall or a ball (excluding Annie or Leviathan), the counter goes down.
var bounce_count=5

func bounced():
	bounce_count-=1
	%BounceCount.text = str(bounce_count)
	print(bounce_count)
	if bounce_count <= 0:
		sc.set_base_stat("HitboxDamagerNote.crit_chance", 1.0)
		sc.set_base_stat("HitboxDamagerNote.crit_multiplier", 2.0)
		# When the counter reaches 0, it Echoes.
		echo()
	
var echoing:bool=false
func echo():
	if echoing:
		return
	echoing=true
	%NoteHitbox.ignore_tick.clear()
	%BounceCount.visible=false
	#It freezes in place while the animation plays. After the animation is finished, delete.
	SoundQueue.play("res://Balls/Fighters/Annie/SFX/gong.ogg", 1.0, 0.2)
	sc.set_base_stat("Ball.freeze", true)
	animation.play("boom")
	
	
		
	await animation.animation_finished
	delete()

func hit_process(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var id = data["ID"]
	if attacker==ball:
		print(id)
		if bounce_count != 0:
			SoundQueue.play("res://Balls/Fighters/Annie/SFX/peghit_low.ogg",1.0 , 0.3)
		bounced()
		if data["CRIT"] and echoing:
			creator_script.echo_hit(victim.get_value_scale())
			StatusEffectManager.set_effect(ball.creator_ball,victim,"SLEEPING",1.7)
		

func delete():
	ball.queue_free()

func check_the_fit():
	match Global.skin_mode:
		"OCWA":
			note_node.modulate = Color(2.311, 1.121, 3.22)
		"OCWO":
			note_node.modulate = Color(1.77, 0.0, 0.387)
		"Halloween":
			#animation.play("spinn",-1, [-1.5,-1,-0.5,0.5,1,1.5].pick_random())
			note_spritelist1 = note_spritelist2
			
			particle1.texture = load("res://Balls/Fighters/Annie/HALLOWEEN/particle2_halloween.png")
			particle2.texture = load("res://Balls/Fighters/Annie/HALLOWEEN/particle3_halloween.png")
			particle3.texture = load("res://Balls/Fighters/Annie/HALLOWEEN/particle1_halloween.png")
var paused = false
func _physics_process(delta: float) -> void:
	if HitstopManager.hitstopped:
		if animation.is_playing() and animation.current_animation == "spinn":
			paused = true
			animation.pause()
	else:
		if paused:
			paused = false
			animation.play()
