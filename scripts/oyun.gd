extends Node2D

@export var gorsel_efekt_acik: bool = true

const GEREKEN_DOLUM = 2.0
const ARKA_PLAN = preload("res://assets/sprites/arka_plan.png")
const GOL_RESMI = preload("res://assets/sprites/gol.png")
const SU_IKON = preload("res://assets/sprites/su_ikon.png")
const DOLUM_SESI = preload("res://assets/sesler/dolum.wav")

var puan = 0
var su = 0
var su_max = 3
var kalan_sure = 60.0
var hedef_puan = 100
var dolum_suresi = 0.0
var oyun_bitti = false
var su_ikonlari = []
var ses_calar

@onready var dron = $Dron
@onready var gol = $Gol
@onready var puan_yazi = $HUD/Gostergeler/PuanYazi
@onready var su_yazi = $HUD/Gostergeler/SuYazi
@onready var sure_yazi = $HUD/Gostergeler/SureYazi
@onready var ipucu_yazi = $HUD/Gostergeler/IpucuYazi

func _ready():
	for yazi in $HUD/Gostergeler.get_children():
		yazi.add_theme_font_size_override("font_size", 28)
		yazi.add_theme_color_override("font_color", Color.WHITE)
		yazi.add_theme_color_override("font_outline_color", Color(0.08, 0.27, 0.14))
		yazi.add_theme_constant_override("outline_size", 8)
	gorselleri_kur()
	ipucu("Ok tuşlarıyla uç. Gölde 2 sn bekle, su dolsun. Boşluk: sula")
	yazilari_guncelle()

func gorselleri_kur():
	# Arka plan: en arkada
	var arka = Sprite2D.new()
	arka.texture = ARKA_PLAN
	arka.centered = false
	arka.z_index = -10
	add_child(arka)

	# Göl resmi: Gol kutusunun tam üstüne oturur, kutunun rengi gizlenir
	var gol_resmi = Sprite2D.new()
	gol_resmi.texture = GOL_RESMI
	gol_resmi.centered = false
	gol_resmi.position = gol.position
	gol_resmi.scale = gol.size / GOL_RESMI.get_size()
	gol_resmi.z_index = -5
	add_child(gol_resmi)
	gol.color = Color(0, 0, 0, 0)

	# Su ikonları: sağ üst köşede 3 damla
	var kutu = HBoxContainer.new()
	kutu.position = Vector2(get_viewport_rect().size.x - 140, 16)
	$HUD.add_child(kutu)
	for i in su_max:
		var ikon = TextureRect.new()
		ikon.texture = SU_IKON
		kutu.add_child(ikon)
		su_ikonlari.append(ikon)

	# Dolum sesi
	ses_calar = AudioStreamPlayer.new()
	ses_calar.stream = DOLUM_SESI
	add_child(ses_calar)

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
		yazilari_guncelle()
		return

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
		ses_calar.play()
		ipucu("Depo doldu!")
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
	for i in su_ikonlari.size():
		if i < su:
			su_ikonlari[i].modulate = Color.WHITE
		else:
			su_ikonlari[i].modulate = Color(0.3, 0.3, 0.3, 0.5)
