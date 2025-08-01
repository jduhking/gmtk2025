class_name Player
extends CharacterBody2D

@export var move_speed : float = 50

@export var block : Block
@export var seeds : int = 99999


func _ready() -> void:
	pass
	#print("current tile: ", snapped(global_position, GameManager.TILE_SIZE * Vector2.ONE))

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
	
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("debug"):
		block.move(GameManager.DIRECTION.RIGHT)
	elif event.is_action_pressed("plant"):
		print("current tile: ", Tile.TILETYPE.keys()[GameManager.check_tile_type(GameManager.get_grid_position(global_position))])
		
