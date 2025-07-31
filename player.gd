class_name Player
extends CharacterBody2D

@export var move_speed : float = 50

func _physics_process(delta: float) -> void:

	var direction = Vector2(Input.get_axis("left", "right"), Input.get_axis("up", "down"))
	
	if Input.is_action_pressed("speed-up"):
		GameManager.speed_up()
	else:
		GameManager.reset_time_speed()
	
	if direction:
		velocity = direction.normalized() * move_speed
	else:
		velocity = Vector2.ZERO


	move_and_slide()
