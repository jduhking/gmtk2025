class_name ButtonBlock 
extends Block

@export var gates : Array[GateBlock] = []
var activated : bool = false

func _on_body_enter(body : Node2D):
	if body is Rock and !activated:
		$ColorRect.color.a = 0.5
		for gate : GateBlock in gates:
			gate.deactivate()
