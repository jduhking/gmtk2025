class_name Game
extends Node2D

@onready var bounds : Node2D = $Bounds
@onready var levels : Array[Level] = []

func _ready() -> void:
	GameManager.game = self
	GameManager.bounds.clear()
	
	for child : Area in bounds.get_children():
		GameManager.bounds.push_back(child)
		
	for level : Level in $Levels.get_children():
		levels.append(level)
		
	print("bounds: ", GameManager.bounds)
	GameManager.go_to_level(GameManager.current_level)
