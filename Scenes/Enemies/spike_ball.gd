extends Node2D

var floorDetected = false
var rayCastValue = 60  ##pixeles iniciales de raycast
var safeTimeOut = false

func _ready() -> void:
	$raycast_floor_detection.target_position.y = rayCastValue
	$safeTime.start()
func _process(delta) :
	if not floorDetected && safeTimeOut:
		$raycast_floor_detection.target_position.y += 8
		if $raycast_floor_detection.is_colliding():
			floorDetected = true
			$raycast_floor_detection.target_position.y -= 8
			init_spikeball()
	$SpikedBall.rotation = -self.rotation
func init_spikeball():
	var numberOfChains = ($raycast_floor_detection.target_position.y - rayCastValue) / 8
	$SpikedBall.position.y += (numberOfChains * 8)
	for i in range(numberOfChains):
		var newRing = preload("res://Scenes/Enemies/One_chain.tscn").instantiate()
		newRing.position = Vector2(0,(8*(i+1)))
		self.add_child(newRing)
		
	$animation_rotation.play("rotation")


func _on_safe_time_timeout() -> void:
	safeTimeOut = true


func _on_area_colition_with_map_body_entered(body: Node2D) -> void:
	$animation_rotation.speed_scale *= -1
