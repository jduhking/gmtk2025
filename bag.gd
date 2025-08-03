class_name Bag
extends Node2D
@onready var animator : AnimatedSprite2D = $Sprite2D


func _on_seed_changed(new_seed : Player.SEED):
	animator.play(Player.SEED.keys()[new_seed].to_lower())
