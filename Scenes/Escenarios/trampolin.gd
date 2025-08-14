extends Node2D

func _ready() -> void:
	pass
	
func _process(delta):
	pass 

func _on_activation_area_body_entered(body: Node2D) -> void:
	$animacion_trampolin.play("launch")
	body.velocity.y= -900
