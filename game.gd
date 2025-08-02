class_name Game
extends Node2D

@onready var bounds : Node2D = $Bounds

func _ready() -> void:
	GameManager.game = self
	for child : Area in bounds.get_children():
		GameManager.bounds.push_back(child)
	GameManager.go_to_level(GameManager.current_level)
