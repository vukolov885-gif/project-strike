extends Control
# Сенсорное управление:
#   левая половина экрана: плавающий джойстик для движения
#   правая половина экрана: поворот камеры (проводишь пальцем)
#   правый нижний угол: кнопка прыжка

const JOY_RADIUS := 110.0

var move_vector := Vector2.ZERO
var look_delta := Vector2.ZERO
var jump_requested := false

var _move_id := -1
var _look_id := -1
var _move_center := Vector2.ZERO
var _move_pos := Vector2.ZERO


func _ready() -> void:
	add_to_group("touch_controls")
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(_delta: float) -> void:
	queue_redraw()


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_on_press(event.index, event.position)
		else:
			_on_release(event.index)
	elif event is InputEventScreenDrag:
		_on_drag(event.index, event.position, event.relative)


func _on_press(id: int, pos: Vector2) -> void:
	var size := get_viewport_rect().size
	if _jump_rect().has_point(pos):
		jump_requested = true
		return
	if pos.x < size.x * 0.5:
		if _move_id == -1:
			_move_id = id
			_move_center = pos
			_move_pos = pos
	else:
		if _look_id == -1:
			_look_id = id


func _on_release(id: int) -> void:
	if id == _move_id:
		_move_id = -1
		move_vector = Vector2.ZERO
	if id == _look_id:
		_look_id = -1


func _on_drag(id: int, pos: Vector2, rel: Vector2) -> void:
	if id == _move_id:
		var offset := (pos - _move_center).limit_length(JOY_RADIUS)
		move_vector = offset / JOY_RADIUS
		_move_pos = _move_center + offset
	elif id == _look_id:
		look_delta += rel


func consume_look() -> Vector2:
	var d := look_delta
	look_delta = Vector2.ZERO
	return d


func consume_jump() -> bool:
	if jump_requested:
		jump_requested = false
		return true
	return false


func _jump_rect() -> Rect2:
	var s := get_viewport_rect().size
	return Rect2(s.x - 230.0, s.y - 230.0, 190.0, 190.0)


func _draw() -> void:
	var jr := _jump_rect()
	draw_rect(jr, Color(1.0, 0.2, 0.2, 0.35))
	draw_string(ThemeDB.fallback_font, jr.position + Vector2(0, jr.size.y * 0.6),
		"ПРЫЖОК", HORIZONTAL_ALIGNMENT_CENTER, jr.size.x, 28, Color.WHITE)
	if _move_id != -1:
		draw_circle(_move_center, JOY_RADIUS, Color(1, 1, 1, 0.15))
		draw_circle(_move_pos, 45.0, Color(1, 1, 1, 0.5))
