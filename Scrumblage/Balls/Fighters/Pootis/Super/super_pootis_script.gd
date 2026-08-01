extends "res://Balls/Fighters/Pootis/mr_pootis_script.gd"
@onready var lariat_player: AnimationPlayer = $"../Rotater/WeaponHolder/WeaponFlipper/WeaponVisual/Lariat"

	
func _ready() -> void:
	super()
	charge_signal.connect(lariat)
	deactivate_hitboxes()
	charge_slowdown=35

func hit_process(data):
	super(data)
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var dmg = data["DAMAGE"]
	var id = data["ID"]
	if victim.is_in_group("AntiInteract"):
		return
	if attacker==ball and id=="ARMS":
		StatusEffectManager.set_effect(ball,victim,"STUNNED",0.3)

func lariat():
	lariat_player.play("Extendretract")
	$"../Rotater".set_a_velocity(12)

func activate_hitboxes():
	sc.set_base_stat("FistHitbox.active",true)
	
func deactivate_hitboxes():
	sc.set_base_stat("FistHitbox.active",false)

func charge():
	super()
	ball.add_to_group("AntiStatus")


func uncharge():
	super()
	ball.add_to_group("AntiStatus")
	
