class_name BombPlant
extends Block


func _ready() -> void:
	GameManager.season_changed.connect(_on_season_changed)

	
func _on_season_changed(new_season : GameManager.SEASON):
	if new_season == GameManager.SEASON.HOT:
		explode()
		
func explode():
	var current_pos = GameManager.get_grid_position(global_position)
	for direction in GameManager.DIRECTION.values():
		print("values: ", direction)
		destroy(current_pos + direction * GameManager.TILE_SIZE)
	queue_free()
	
func destroy(tile : Vector2):
	var result = GameManager.is_tile_occupied(tile)
	if result:
		var obj : Node2D = result[0].collider.owner 
		#print("obj: ", obj)
		if obj.has_meta("ExplodableComponent"):
			var component = obj.get_node("ExplodableComponent") as ExplodableComponent
			component.explode()
			return
	result = GameManager.is_tile_occupied(tile,1)
	if result:
		var obj : Node2D = result[0].collider.owner 
		#print("obj: ", obj)
		if obj.has_meta("ExplodableComponent"):
			var component = obj.get_node("ExplodableComponent") as ExplodableComponent
			component.explode()	
			return
			
	print("didn't blow up anything")
