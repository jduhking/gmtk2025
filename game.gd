class_name Game
extends Node2D

@onready var bounds : Node2D = $Bounds

func _ready() -> void:
	GameManager.game = self
	for child : Area in bounds.get_children():
		GameManager.bounds.push_back(child)
	var area : Area = GameManager.bounds[GameManager.current_level]
	GameManager.cam.update_bounds(area.max_y, area.min_y, area.max_x, area.min_x)
