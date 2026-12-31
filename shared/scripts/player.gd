extends CharacterBody3D

@export var walk := 5.2
@export var sprint := 8.5
@export var acceleration := 40.0
@export var air_control := 16.0
@export var jump_speed := 8.1
@export var gravity := 23.0
@export var grace := 0.11
@export var buffer := 0.14
@export var sensitivity := 0.003
@onready var arm: SpringArm3D = $Pivot/Arm
@onready var pivot: Node3D = $Pivot
@onready var model: Node3D = $Model
var zoom := 5.2
var queued := 0.0
var coyote := 0.0
func _ready() -> void:
	arm.add_excluded_object(get_rid())
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func reset() -> void:
	position = Vector3(0,.02,9)
	velocity = Vector3.ZERO
	pivot.rotation.y = 0
	model.rotation.y = 0
	arm.rotation.x = -.28
	zoom = 5.2
	queued = 0
	coyote = 0
	reset_physics_interpolation()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_ESCAPE: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			KEY_R: reset()
			KEY_SPACE: queued = buffer
	if event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_LEFT: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			MOUSE_BUTTON_WHEEL_UP: zoom = maxf(1.6,zoom-.55)
			MOUSE_BUTTON_WHEEL_DOWN: zoom = minf(9,zoom+.55)
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		pivot.rotate_y(-event.screen_relative.x*sensitivity)
		arm.rotation.x = clampf(arm.rotation.x-event.screen_relative.y*sensitivity,-1.24,.45)

func _physics_process(dt: float) -> void:
	var x := float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A))
	var z := float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W))
	var direction := pivot.basis * Vector3(x,0,z).normalized()
	var target := direction * (sprint if Input.is_key_pressed(KEY_SHIFT) else walk)
	var flat := Vector3(velocity.x,0,velocity.z).move_toward(target,dt*(acceleration if is_on_floor() else air_control))
	velocity.x = flat.x
	velocity.z = flat.z
	coyote = grace if is_on_floor() else coyote-dt
	if queued > 0 and coyote > 0:
		velocity.y = jump_speed
		queued = 0
		coyote = 0
	else:
		velocity.y -= gravity*dt
	queued -= dt
	move_and_slide()
	if position.y < -6: reset()
	if direction.length_squared() > 0:
		model.rotation.y = lerp_angle(model.rotation.y,atan2(-direction.x,-direction.z),1-exp(-18*dt))
	arm.spring_length = lerpf(arm.spring_length,zoom,1-exp(-14*dt))
	model.animate(dt,velocity,is_on_floor())
