extends Node2D

const IPUCU = "E: su doldur  |  Boşluk: ağacı sula  |  Esc: menü"

var puan: int = 0
var su: int = 0
var su_max: int = 3
var kalan_sure: float = 60.0
var oyun_bitti: bool = false

@onready var puan_yazi = $HUD/Gostergeler/PuanYazi
@onready var su_yazi = $HUD/Gostergeler/SuYazi
@onready var sure_yazi = $HUD/Gostergeler/SureYazi
@onready var ipucu_yazi = $HUD/Gostergeler/IpucuYazi

func _ready():
	for yazi in $HUD/Gostergeler.get_children():
		yazi.add_theme_font_size_override("font_size", 28)
	ipucu_yazi.text = IPUCU
	guncelle()

func _process(delta):
	if oyun_bitti:
		return
	kalan_sure -= delta
	if kalan_sure <= 0:
		kalan_sure = 0
		bitir("Süre doldu! Kaybettin.")
	guncelle()

func _unhandled_input(event):
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	if event.keycode == KEY_ESCAPE:
		get_tree().change_scene_to_file("res://scenes/ana_menu.tscn")
		return
	if oyun_bitti:
		return
	if event.keycode == KEY_E:
		su = su_max
		ipucu_yazi.text = IPUCU
	elif event.keycode == KEY_SPACE:
		if su > 0:
			su -= 1
			puan += 10
			if puan >= 100:
				bitir("Kazandın! Orman kurtuldu!")
		else:
			ipucu_yazi.text = "Depo boş! Önce E ile su doldur."
	guncelle()

func guncelle():
	puan_yazi.text = "Puan: %d / 100" % puan
	su_yazi.text = "Su: %d / %d" % [su, su_max]
	sure_yazi.text = "Süre: %d" % ceil(kalan_sure)

func bitir(mesaj):
	oyun_bitti = true
	ipucu_yazi.text = mesaj + "  (Esc: menü)"
