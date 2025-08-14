extends Sprite2D
var floorDetected = false
func _ready() -> void:
	pass
func _process(delta) :
	if not floorDetected:
		$raycast_floor_detection.target_position.y += 5
		if $raycast_floor_detection.is_colliding():
			floorDetected = true
			print("Suelo detectado")
