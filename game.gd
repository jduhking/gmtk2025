class_name Game
extends Node2D

@onready var bounds : Node2D = $Bounds

func _ready() -> void:
	GameManager.game = self
	GameManager.bounds.clear()
	for child : Area in bounds.get_children():
		GameManager.bounds.push_back(child)
		
	print("bounds: ", GameManager.bounds)
	GameManager.change_state(GameManager.GameState.GAME)
