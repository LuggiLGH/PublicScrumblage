extends Area2D
## Custom hurtbox thing wip experimental
## Due to the fact I made contact damage detection based on rigidbody contact,
## I need to use this custom hitbox for edgecase stuff

@export var ball:BallBodyBase
@export var ignore_list:Array

func _ready() -> void:
	body_entered.connect(body_enter)


func body_enter(body):
	if ignore_list.has(body) or !(body is BallBodyBase) or body==ball:
		return
	body.bounce_ball.emit(ball)
