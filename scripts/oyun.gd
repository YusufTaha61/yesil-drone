extends Node2D

@export var gorsel_efekt_acik: bool = true

const GEREKEN_DOLUM = 2.0

var puan = 0
var su = 0
var su_max = 3
var kalan_sure = 60.0
var hedef_puan = 100
var dolum_suresi = 0.0
var oyun_bitti = false

@onready var dron = $Dron
@onready var gol = $Gol
@onready var puan_yazi = $HUD/Gostergeler/PuanYazi
@onready var su_yazi = $HUD/Gostergeler/SuYazi
@onready var sure_yazi = $HUD/Gostergeler/SureYazi
@onready var ipucu_yazi = $HUD/Gostergeler/IpucuYazi

func _ready():
	for yazi in $HUD/Gostergeler.get_children():
		yazi.add_theme_font_size_override("font_size", 28)
	ipucu("Ok tuşlarıyla uç. Gölde 2 sn bekle, su dolsun. Boşluk: sula")
	yazilari_guncelle()

func _process(delta):
	if Input.is_action_just_pressed("ui_cancel"):
		get_tree().change_scene_to_file("res://scenes/ana_menu.tscn")
		return
	if oyun_bitti:
		return

	kalan_sure -= delta
	if kalan_sure <= 0:
		kalan_sure = 0
		bitir("Süre bitti! Kaybettin.")

	su_doldurma(delta)

	if Input.is_action_just_pressed("ui_accept"):
		sula()

	yazilari_guncelle()

func su_doldurma(delta):
	var golde = gol.get_rect().has_point(dron.position)
	if not golde:
		if dolum_suresi > 0:
			ipucu("Erken çıktın, dolum sıfırlandı.")
		dolum_suresi = 0
		return
	if su >= su_max:
		dolum_suresi = 0
		ipucu("Depo zaten dolu!")
		return
	dolum_suresi += delta
	ipucu("Su dolduruluyor: %.1f / 2.0 sn" % dolum_suresi)
	if dolum_suresi >= GEREKEN_DOLUM:
		su = su_max
		dolum_suresi = 0
		if gorsel_efekt_acik:
			dolum_efekti()

func dolum_efekti():
	dron.modulate = Color(0.3, 0.6, 1.0)
	var t = create_tween()
	t.tween_property(dron, "modulate", Color.WHITE, 0.5)

func sula():
	if su <= 0:
		ipucu("Depo boş! Önce gölden su al.")
		return
	su -= 1
	puan += 10
	ipucu("Ağaç sulandı! +10 puan")
	if puan >= hedef_puan:
		bitir("Kazandın!")

func bitir(mesaj):
	oyun_bitti = true
	ipucu(mesaj + " Menü için Esc")

func ipucu(metin):
	ipucu_yazi.text = metin

func yazilari_guncelle():
	puan_yazi.text = "Puan: %d" % puan
	su_yazi.text = "Su: %d / %d" % [su, su_max]
	sure_yazi.text = "Süre: %d" % ceil(kalan_sure)
