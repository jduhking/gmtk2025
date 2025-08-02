class_name ExplodableComponent
extends Component

@export var after_explosion_tile : PackedScene
@export var spawn_new_block : bool = false

func explode():
	print("exploded")
	if spawn_new_block:
		var outer_parent = owner.get_parent()
		var new_tile = after_explosion_tile.instantiate()
		outer_parent.add_child(new_tile)
		new_tile.position = owner.position
	owner.queue_free()
	
