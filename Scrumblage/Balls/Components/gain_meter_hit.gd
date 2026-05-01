extends Node
@onready var behaviour_script:BehaviourScript=get_parent()
@export var enabled:bool=true
@export var id :String=""
@export var multiplier:float =1.0
@export var meter_manager:MeterManager
signal gained
func _ready():
	EventManager._successfully_damaged_.connect(hit_process)

func hit_process(data):
	if !enabled:
		return
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var dmg = data["DAMAGE"]
	var _id = data["ID"]
	var meter_scale = data["METER_SCALE"]
	if attacker==behaviour_script.ball or behaviour_script.spawn_list.has(attacker):
		if _id!=id:
			return
		if victim.is_in_group("AntiInteract"):
			return
		if !victim.is_in_group("Main"):
			meter_manager.gain_meter(dmg*multiplier*Global.ALT_SCALE*meter_scale)
		else:
			meter_manager.gain_meter(dmg*multiplier*meter_scale)
		gained.emit(meter_manager.meter)
