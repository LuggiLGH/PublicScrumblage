extends Marker2D

var offseter:float=150.0
var hor_offseter:float = 640

func _ready():
	var counter:int=0
	
	for i in get_tree().get_nodes_in_group("BStats"):
		i.position=position+Vector2(counter%2*hor_offseter,floor(counter/2)*offseter)
		counter+=1
