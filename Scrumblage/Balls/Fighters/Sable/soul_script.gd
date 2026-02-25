extends BehaviourScript
@onready var line_2d = $"../Line2D"

var linked_target: BallBodyBase
@onready var health_manager = $"../HealthManager"


func _ready():
	super()
	health_manager.health_changed.connect(update)
	# Ensure line_2d has 2 points
	line_2d.points = [Vector2.ZERO, Vector2.ZERO]
		
	
func _process(delta):
	# Update health label
	$"../HealthLabel2".text = str(linked_target.stat_controller.get_stat("HealthManager.health"))
	
	# Update Line2D points
	if linked_target:
		# Local position of this object
		var start_pos = Vector2.ZERO
		# Convert linked_target global position to local if needed
		var end_pos = line_2d.to_local(linked_target.global_position)
		line_2d.points[0] = start_pos
		line_2d.points[1] = end_pos


func update(val):
	linked_target.stat_controller.set_base_stat("HealthManager.health", health_manager.health)
