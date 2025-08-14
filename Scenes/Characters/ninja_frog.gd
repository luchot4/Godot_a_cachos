extends CharacterBody2D

const SPEED = 300.0
const JUMP_VELOCITY = -400.0

var direction
var allow_animation:bool = false
var leaved_floor:bool = false
var had_jump:bool = false
var max_jump: int = 2
var cont_jump : int = 0
var double_jump:bool = false
var ray_cast_dimension = 10.5 
var stack_on_wall: bool = false
var health = 100

func _ready():
	$animaciones.play("appear")
	$RayCast_Walljump.target_position.x = ray_cast_dimension

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if is_on_floor():
		leaved_floor = false
		had_jump = false
		cont_jump = 0
	if not is_on_floor():
		if not leaved_floor:
			$coyote_timer.start()
			leaved_floor = true
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and right_to_jump():
		if cont_jump == 1:
			double_jump = true
		cont_jump+=1
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	direction = Input.get_axis("ui_left", "ui_right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	
	#print(velocity)
	if $RayCast_Walljump.get_collider():
		if $RayCast_Walljump.get_collider().is_in_group("wall_jump"):
			if velocity.y > 0:
				cont_jump= 0
				velocity.y = 0
				stack_on_wall = true
		else: stack_on_wall = false
	else: stack_on_wall = false
	move_and_slide()
	decide_animation()

	
func decide_animation():
	if direction < 0:
		$animaciones.flip_h = true
		$RayCast_Walljump.target_position.x = -ray_cast_dimension
	elif direction > 0 :
		$animaciones.flip_h = false
		$RayCast_Walljump.target_position.x = ray_cast_dimension
	if double_jump:
		double_jump= false
		allow_animation = false
		$animaciones.play("double_jump ")
	if not allow_animation : return
	#EJES DE LAS X
	if stack_on_wall:
		$animaciones.play("wall_jump")
	else: 
		if velocity.x == 0:
			$animaciones.play("idle")
		elif velocity.x < 0:
			$animaciones.play("run")
		elif velocity.x > 0:
			$animaciones.play("run")
		#EJES DE LAS Y
		if velocity.y > 0:
			$animaciones.play("fall ")
		elif velocity.y < 0:
			$animaciones.play("jump_up ")

#FUNCION PARA PODER SALTAR AL BORDE DEL BLOQUE (Coyote timer)
func right_to_jump():
	if had_jump :
		if cont_jump < max_jump: return true
		else:  return false
	if is_on_floor() || stack_on_wall : 
		had_jump = true
		return true
	elif not $coyote_timer.is_stopped():
		had_jump = true
		return true

func _on_animaciones_animation_finished() -> void:
	#print($animaciones.animation)
		allow_animation = true

func _on_coyote_timer_timeout() -> void:
	pass

func _on_damage_detection_area_shape_entered(area_rid: RID, area: Area2D, area_shape_index: int, local_shape_index: int) -> void:
	health -=10
	print(health)
