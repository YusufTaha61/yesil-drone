extends Control

func _ready():
	$Ortala/Liste/Basla.pressed.connect(_on_basla_pressed)
	$Ortala/Liste/Cik.pressed.connect(_on_cik_pressed)

func _on_basla_pressed():
	get_tree().change_scene_to_file("res://scenes/oyun.tscn")

func _on_cik_pressed():
	get_tree().quit()
