class_name Utils

static func intersect_shape(actor : Node2D, position : Vector2, shape : Shape2D, collide_with_areas : bool, collide_with_bodies : bool, collision_mask : int, exclusions : Array = []):
	var query := PhysicsShapeQueryParameters2D.new()
	query.transform.origin = position
	query.shape = shape
	query.collide_with_areas = collide_with_areas
	query.collide_with_bodies = collide_with_bodies
	query.collision_mask = collision_mask
	query.exclude = exclusions
	var state_space := actor.get_world_2d().direct_space_state
	var result  = state_space.intersect_shape(query)
	#print("result: ", result, " at position: ", position)
	return result


static func kill_tween(tween : Tween):
	if tween:
		tween.kill()
		
static func property_tween(calling_object : Node2D, tween : Tween, object : Node2D, property : NodePath, final_value : Variant, duration: float,  callback : Callable = func ():, trans : Tween.TransitionType = Tween.TransitionType.TRANS_LINEAR, ease : Tween.EaseType = Tween.EaseType.EASE_IN_OUT) -> Tween:
	kill_tween(tween)
	tween = calling_object.get_tree().create_tween().set_trans(trans).set_ease(ease)
	tween.tween_property(object, property, final_value, duration)
	tween.tween_callback(callback)
	return tween
	
	
static func snap_floor(value : float, step : float) -> float:
	return floor(value / step) * step
	
