class_name Area
extends Node2D

@onready var min_x : float = $MinX.global_position.x
@onready var max_x : float = $MaxX.global_position.x
@onready var min_y : float = $MinY.global_position.y
@onready var max_y : float = $MaxY.global_position.y
@onready var spawn_point : Vector2 = $SpawnPoint.global_position
