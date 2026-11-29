extends Control

# Başla: 3D Yeşil Dron (Modül 12). Eski 2D sürüm "2D Sürüm" düğmesinde duruyor.

func _ready():
	$Ortala/Liste/Hedef.text = "Hedef: 120 saniyede 3 yangını söndür, yerlerine fidan dik!"
	$Ortala/Liste/Basla.pressed.connect(_on_basla_pressed)
	$Ortala/Liste/Cik.pressed.connect(_on_cik_pressed)
	# Eski 2D oyun silinmedi, menüden açılabilir
	var eski = Button.new()
	eski.text = "2D Sürüm"
	eski.pressed.connect(_on_eski_pressed)
	$Ortala/Liste.add_child(eski)
	$Ortala/Liste.move_child(eski, $Ortala/Liste/Cik.get_index())

func _on_basla_pressed():
	get_tree().change_scene_to_file("res://scenes/oyun_3d.tscn")

func _on_eski_pressed():
	get_tree().change_scene_to_file("res://scenes/oyun.tscn")

func _on_cik_pressed():
	get_tree().quit()
