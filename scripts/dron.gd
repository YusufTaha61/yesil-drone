extends Node2D

@export var hiz: float = 300.0
@export var ivme: float = 1200.0
@export var surtunme: float = 900.0
@export var egilme: float = 0.25

var puan: int = 0
var hareket: Vector2 = Vector2.ZERO

func _process(delta):
	var yon = Vector2.ZERO
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A):
		yon.x -= 1
	if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
		yon.x += 1
	if Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W):
		yon.y -= 1
	if Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S):
		yon.y += 1
	yon = yon.normalized()

	if yon != Vector2.ZERO:
		hareket = hareket.move_toward(yon * hiz, ivme * delta)
	else:
		hareket = hareket.move_toward(Vector2.ZERO, surtunme * delta)
	position += hareket * delta

	var ekran = get_viewport_rect().size
	position.x = clamp(position.x, 0, ekran.x)
	position.y = clamp(position.y, 0, ekran.y)

	rotation = lerp(rotation, hareket.x / hiz * egilme, 10 * delta)
