extends CharacterBody3D
# Игрок: движение, прыжок, камера от первого лица.
# Работает с клавиатурой и мышью на ПК и с сенсорным управлением на Android.

const SPEED := 5.0
const JUMP_VELOCITY := 5.0
const MOUSE_SENS := 0.0025
const TOUCH_SENS := 0.004

@onready var head: Node3D = $Head
var touch = null
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")


func _ready() -> void:
	touch = get_tree().get_first_node_in_group("touch_controls")
	if not OS.has_feature("mobile"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_look(event.relative * MOUSE_SENS)
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _look(rad: Vector2) -> void:
	rotate_y(-rad.x)
	head.rotation.x = clamp(head.rotation.x - rad.y, deg_to_rad(-85.0), deg_to_rad(85.0))


func _physics_process(delta: float) -> void:
	if touch:
		var d: Vector2 = touch.consume_look()
		if d != Vector2.ZERO:
			_look(d * TOUCH_SENS)

	if not is_on_floor():
		velocity.y -= gravity * delta

	var jump := Input.is_action_just_pressed("ui_accept")
	if touch and touch.consume_jump():
		jump = true
	if jump and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var input := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if touch and touch.move_vector != Vector2.ZERO:
		input = touch.move_vector

	var dir: Vector3 = (transform.basis * Vector3(input.x, 0.0, input.y)).normalized()
	velocity.x = dir.x * SPEED
	velocity.z = dir.z * SPEED

	move_and_slide()
