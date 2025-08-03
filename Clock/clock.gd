class_name Clock
extends Node2D

@export var clock_number : int = 0

func _on_body_enter(body : Node2D):
	if body is Player:
		GameManager.change_state(GameManager.GameState.WIN)
		queue_free()
