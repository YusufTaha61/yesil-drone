extends Node3D

# Modül 9: Basit 3D sahne.
# A/B karşılaştırması: SADECE kamera türü değişir (C tuşu).
# Kamera konumu, açısı, ışık ve nesneler aynı kalır.

const DRON_HIZI := 4.0
const SINIR := 12.0

@onready var kamera: Camera3D = $Kamera
@onready var dron: Node3D = $Dron
@onready var yangin: Node3D = $Yangin
@onready var bilgi: Label = $Arayuz/Bilgi
@onready var pervaneler := [$Dron/Pervane1, $Dron/Pervane2, $Dron/Pervane3, $Dron/Pervane4]

var zaman := 0.0
var donmus := false  # P ile durdurulunca A/B ekran görüntüleri birebir aynı olur

func _ready():
	bilgiyi_guncelle()

func _process(delta):
	if donmus:
		return
	zaman += delta

	# Dron hareketi (oklar veya WASD)
	var yon := Vector3.ZERO
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A):
		yon.x -= 1
	if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
		yon.x += 1
	if Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W):
		yon.z -= 1
	if Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S):
		yon.z += 1
	dron.position += yon.normalized() * DRON_HIZI * delta
	dron.position.x = clamp(dron.position.x, -SINIR, SINIR)
	dron.position.z = clamp(dron.position.z, -SINIR, SINIR)

	# Dron hafifçe süzülsün, pervaneler dönsün
	dron.position.y = 2.0 + sin(zaman * 2.0) * 0.12
	for p in pervaneler:
		p.rotate_y(25.0 * delta)

	# Alevler titreşsin
	yangin.scale.y = 1.0 + sin(zaman * 11.0) * 0.08

func _unhandled_input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_C:
			if kamera.projection == Camera3D.PROJECTION_PERSPECTIVE:
				kamera.projection = Camera3D.PROJECTION_ORTHOGONAL
			else:
				kamera.projection = Camera3D.PROJECTION_PERSPECTIVE
			bilgiyi_guncelle()
		elif event.keycode == KEY_P:
			donmus = not donmus
			bilgiyi_guncelle()
		elif event.keycode == KEY_ESCAPE:
			get_tree().change_scene_to_file("res://scenes/ana_menu.tscn")

func bilgiyi_guncelle():
	var tur := "A: Perspektif"
	if kamera.projection == Camera3D.PROJECTION_ORTHOGONAL:
		tur = "B: Ortografik"
	var durum := ""
	if donmus:
		durum = "  (DURDURULDU)"
	bilgi.text = tur + durum + "\nC: kamera türü   P: durdur   WASD/oklar: dron   Esc: menü"
