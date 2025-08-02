class_name GateBlock
extends Block


func deactivate():
	set_collision_layer_value(2, false)
	$ColorRect.color.a = 0.25
