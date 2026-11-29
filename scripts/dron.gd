extends Node2D

var hiz: float = 100.0
var puan: int = 0

func _ready():
	puan += 150
	print(puan)

func _process(delta):
	position.x += hiz * delta
