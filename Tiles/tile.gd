class_name Tile
extends Node

@onready var animator : AnimationPlayer = $AnimationPlayer
@onready var sprite : Sprite2D = $Sprite2D

func _ready() -> void:
	GameManager.season_changed.connect(_on_season_change)

func _on_season_change(new_season : GameManager.SEASON):
	animator.play(GameManager.SEASON.keys()[new_season].to_lower())
