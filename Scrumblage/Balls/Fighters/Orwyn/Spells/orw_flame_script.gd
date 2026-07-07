extends BehaviourScript

@onready var cpu_particles_2d = $"../CPUParticles2D"

var lifetime :float = 0.7

func _process(delta):
	if HitstopManager.hitstopped:
		return
	lifetime-=delta
	if lifetime<=0.0 and cpu_particles_2d.emitting==true:
		remove()

func hit_process(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	if attacker==ball:
		#remove()
		StatusEffectManager.set_effect(victim,"BURNING",0.3,{"SOURCE":ball})


func remove():
	cpu_particles_2d.emitting=false
	sc.set_base_stat("Hitbox.active",false)
	await delay(0.4)
	ball.queue_free()
