class_name ButtonBlock 
extends Block

func _on_body_enter(body : Node2D):
	if body is Rock:
		$ColorRect.color.a = 0.5
		print("activated!")
