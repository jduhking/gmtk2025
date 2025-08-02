class_name Clock
extends Node2D

@export var clock_number : int = 0

func _on_body_enter(body : Node2D):
	if body is Player:
		print("collected")
		queue_free()
		GameManager.change_state(GameManager.GameState.WIN)
