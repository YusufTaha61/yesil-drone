extends Node3D

# Modül 12: 3D Yeşil Dron (docs/oyun-fikrim.md belgesine göre).
# Sahnedeki her şey (ada, göl, yangınlar, dron, ışık, kamera, arayüz, sesler)
# bu betikte koddan kurulur. Böylece editör kaydı sahneyi bozamaz.
#
# Kurallar:
#   WASD / oklar: uç (sabit yükseklik, 20x20 alan)
#   Gölde 2 sn bekle: su 100 olur
#   Space: yakındaki yangını söndür (50 su, +100 puan)
#   E: söndürülmüş yere fidan dik (+50 puan)
#   120 sn içinde 3 yangın + 3 fidan = kazan, süre biterse kaybet

# ---------- Ayarlar ----------
const SURE := 120.0
const HIZ := 6.0
const YUKSEKLIK := 3.0
const SINIR := 10.0            # alan -10..+10 (20 x 20)
const YAKIN := 2.5             # "yakın" mesafesi (yatay)
const DOLUM_SURESI := 2.0
const SU_MAX := 100
const SONDURME_SUYU := 50
const SONDURME_PUANI := 100
const FIDAN_PUANI := 50

const GOL_YERI := Vector3(-7.0, 0.0, -6.0)
const GOL_YARICAP := 2.5
const YANGIN_YERLERI := [Vector3(6.0, 0.0, -5.5), Vector3(5.5, 0.0, 5.5), Vector3(-5.5, 0.0, 5.0)]
const AGAC_YERLERI := [Vector3(-1.5, 0, -8.0), Vector3(2.5, 0, -8.5), Vector3(8.5, 0, 0.5), Vector3(-9.0, 0, 0.5), Vector3(0.5, 0, 8.8), Vector3(-2.0, 0, 1.5)]
const KAYA_YERLERI := [Vector3(1.5, 0, -3.0), Vector3(-3.5, 0, -2.5), Vector3(8.8, 0, -8.5), Vector3(-8.8, 0, 8.6), Vector3(3.0, 0, 2.5)]

# Renkler (stil: temiz, düz, hafif mat)
const R_ADA := Color("6cc04a")
const R_ADA_KENAR := Color("c9b27a")
const R_DENIZ := Color("8fd3f4")
const R_GOL := Color("2f8fe0")
const R_DRON := Color("2ec4b6")
const R_BEYAZ := Color("f7fbfa")
const R_ALEV1 := Color("ff8a1f")
const R_ALEV2 := Color("ffd23f")
const R_YANIK := Color("4a3b2f")
const R_FIDAN := Color("9be564")
const R_AGAC := Color("3f9e4d")
const R_GOVDE := Color("8a5a3b")
const R_KAYA := Color("a7adb3")
const R_YAZI := Color("1e5631")

# ---------- Durum ----------
var su := 0
var puan := 0
var kalan := SURE
var bekleme := 0.0
var oyunda := false          # Başla'ya basılınca true, oyun bitince false
var ses_acik := true
var zaman := 0.0

# Her yangın için: { "kok": Node3D, "alev": Node3D, "yanik": MeshInstance3D, "yaniyor": bool, "fidan": Node3D }
var yanginlar: Array = []

# Düğümler
var dron: Node3D
var pervaneler: Array = []
var dolum_halkasi: MeshInstance3D
var kamera: Camera3D

# Arayüz
var su_yazi: Label
var su_cubuk: ProgressBar
var puan_yazi: Label
var sure_yazi: Label
var hedef_yazi: Label
var mesaj_yazi: Label
var ses_dugme: Button
var baslangic_paneli: Control
var sonuc_paneli: Control
var sonuc_baslik: Label
var sonuc_detay: Label
var mesaj_tween: Tween

# Sesler
var ses_pervane: AudioStreamPlayer
var ses_dolum: AudioStreamWAV
var ses_sondur: AudioStreamWAV
var ses_fidan: AudioStreamWAV
var ses_dugme_tik: AudioStreamWAV
var ses_kazan: AudioStreamWAV
var ses_kaybet: AudioStreamWAV
var ses_uyari: AudioStreamWAV


func _ready() -> void:
	sesleri_uret()
	dunyayi_kur()
	arayuzu_kur()
	ses_acik = not AudioServer.is_bus_mute(0)
	ses_dugme.text = "Ses: Açık" if ses_acik else "Ses: Kapalı"
	sifirla()
	baslangic_paneli.visible = true


# =====================================================================
#  OYUN DÖNGÜSÜ
# =====================================================================

func _process(delta: float) -> void:
	zaman += delta
	animasyonlar(delta)
	if not oyunda:
		return

	# Önce süre: süre ile son eylem aynı karede biterse kaybedilir.
	kalan -= delta
	if kalan <= 0.0:
		kalan = 0.0
		bitir(false)
		return

	hareket(delta)
	su_doldurma(delta)
	hud_guncelle()


func _unhandled_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k == null or not k.pressed or k.echo:
		return
	var tus: int = k.keycode
	if tus == KEY_ESCAPE:
		get_tree().change_scene_to_file("res://scenes/ana_menu.tscn")
		return
	if not oyunda:
		if tus == KEY_ENTER or tus == KEY_KP_ENTER:
			if baslangic_paneli.visible or sonuc_paneli.visible:
				_on_basla()
		return
	if tus == KEY_SPACE:
		sondur()
		get_viewport().set_input_as_handled()
	elif tus == KEY_E:
		fidan_dik()


func hareket(delta: float) -> void:
	var yon := Vector3.ZERO
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A):
		yon.x -= 1
	if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
		yon.x += 1
	if Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W):
		yon.z -= 1
	if Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S):
		yon.z += 1
	yon = yon.normalized()
	dron.position.x = clamp(dron.position.x + yon.x * HIZ * delta, -SINIR, SINIR)
	dron.position.z = clamp(dron.position.z + yon.z * HIZ * delta, -SINIR, SINIR)
	# Gidiş yönüne hafif eğilme (oyun hissi)
	dron.rotation.z = lerp(dron.rotation.z, -yon.x * 0.25, 8.0 * delta)
	dron.rotation.x = lerp(dron.rotation.x, yon.z * 0.25, 8.0 * delta)


func su_doldurma(delta: float) -> void:
	var golde := yatay_mesafe(dron.position, GOL_YERI) <= GOL_YARICAP
	if not golde or su >= SU_MAX:
		bekleme = 0.0
		dolum_halkasi.visible = false
		return
	bekleme += delta
	dolum_halkasi.visible = true
	var oran: float = clamp(bekleme / DOLUM_SURESI, 0.0, 1.0)
	dolum_halkasi.scale = Vector3.ONE * (0.4 + oran * 0.9)
	if bekleme >= DOLUM_SURESI:
		su = SU_MAX
		bekleme = 0.0
		dolum_halkasi.visible = false
		cal(ses_dolum)
		mesaj("Su doldu! Yangına git, Space ile söndür.", Color("2f8fe0"))
		parlama(dron, Color("8fd3ff"))


func sondur() -> void:
	var y: Variant = en_yakin(func(k: Dictionary) -> bool: return k["yaniyor"])
	if y == null:
		uyar("Yakında yangın yok")
		return
	if su < SONDURME_SUYU:
		uyar("Su yetmiyor (en az 50)")
		return
	su -= SONDURME_SUYU
	puan += SONDURME_PUANI
	y["yaniyor"] = false
	cal(ses_sondur)
	su_damlalari(y["kok"].position)
	var alev: Node3D = y["alev"]
	var t := create_tween()
	t.tween_interval(0.35)
	t.tween_property(alev, "scale", Vector3(1.3, 0.01, 1.3), 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(func() -> void: alev.visible = false)
	y["yanik"].visible = true
	mesaj("Yangın söndü! +100   Şimdi E ile fidan dik.", Color("1e7d3a"))
	hud_guncelle()
	kazanma_kontrol()


func fidan_dik() -> void:
	var y: Variant = en_yakin(func(k: Dictionary) -> bool: return not k["yaniyor"] and k["fidan"] == null)
	if y == null:
		uyar("Fidan sadece söndürülmüş yere dikilir")
		return
	puan += FIDAN_PUANI
	var fidan := fidan_yap()
	fidan.position = y["kok"].position
	add_child(fidan)
	y["fidan"] = fidan
	# Kısa büyüme efekti
	fidan.scale = Vector3(0.01, 0.01, 0.01)
	var t := create_tween()
	t.tween_property(fidan, "scale", Vector3.ONE, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var yanik: MeshInstance3D = y["yanik"]
	var t2 := create_tween()
	t2.tween_property(yanik, "scale", Vector3(0.01, 1, 0.01), 0.6)
	cal(ses_fidan)
	mesaj("Fidan dikildi! +50", Color("1e7d3a"))
	hud_guncelle()
	kazanma_kontrol()


func kazanma_kontrol() -> void:
	if sondurulen_sayisi() == 3 and fidan_sayisi() == 3:
		bitir(true)


func bitir(kazandi: bool) -> void:
	oyunda = false
	dolum_halkasi.visible = false
	ses_pervane.stop()
	hud_guncelle()
	sonuc_paneli.visible = true
	if kazandi:
		cal(ses_kazan)
		sonuc_baslik.text = "Kazandın!"
		sonuc_baslik.add_theme_color_override("font_color", Color("1e7d3a"))
		sonuc_detay.text = "Ada yeniden yeşerdi.\nPuan: %d   Kalan süre: %d sn" % [puan, ceili(kalan)]
	else:
		cal(ses_kaybet)
		sonuc_baslik.text = "Süre bitti!"
		sonuc_baslik.add_theme_color_override("font_color", Color("c0392b"))
		sonuc_detay.text = "Yangın: %d/3   Fidan: %d/3\nPuan: %d" % [sondurulen_sayisi(), fidan_sayisi(), puan]


func sifirla() -> void:
	su = 0
	puan = 0
	kalan = SURE
	bekleme = 0.0
	dron.position = Vector3(0, YUKSEKLIK, 0)
	dron.rotation = Vector3.ZERO
	for y in yanginlar:
		y["yaniyor"] = true
		var alev: Node3D = y["alev"]
		alev.visible = true
		alev.scale = Vector3.ONE
		var yanik: MeshInstance3D = y["yanik"]
		yanik.visible = false
		yanik.scale = Vector3.ONE
		if y["fidan"] != null:
			y["fidan"].queue_free()
			y["fidan"] = null
	mesaj_yazi.text = ""
	hud_guncelle()


func _on_basla() -> void:
	cal(ses_dugme_tik)
	sifirla()
	baslangic_paneli.visible = false
	sonuc_paneli.visible = false
	oyunda = true
	ses_pervane.play()
	mesaj("Önce gölün üstünde 2 sn bekle, su dolsun.", Color("2f8fe0"))


func _on_menu() -> void:
	cal(ses_dugme_tik)
	get_tree().change_scene_to_file("res://scenes/ana_menu.tscn")


func _on_ses() -> void:
	ses_acik = not ses_acik
	AudioServer.set_bus_mute(0, not ses_acik)
	ses_dugme.text = "Ses: Açık" if ses_acik else "Ses: Kapalı"
	cal(ses_dugme_tik)


# ---------- Yardımcılar ----------

func yatay_mesafe(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


# Şarta uyan, YAKIN mesafedeki en yakın yangın yerini döndürür (yoksa null).
func en_yakin(sart: Callable) -> Variant:
	var en: Variant = null
	var en_mesafe := YAKIN
	for y in yanginlar:
		if not sart.call(y):
			continue
		var m := yatay_mesafe(dron.position, y["kok"].position)
		if m <= en_mesafe:
			en_mesafe = m
			en = y
	return en


func sondurulen_sayisi() -> int:
	var n := 0
	for y in yanginlar:
		if not y["yaniyor"]:
			n += 1
	return n


func fidan_sayisi() -> int:
	var n := 0
	for y in yanginlar:
		if y["fidan"] != null:
			n += 1
	return n


func uyar(metin: String) -> void:
	cal(ses_uyari)
	mesaj(metin, Color("c0392b"))
	# Hafif sarsıntı
	var x := dron.position.x
	var t := create_tween()
	t.tween_property(dron, "position:x", x + 0.15, 0.05)
	t.tween_property(dron, "position:x", x - 0.15, 0.05)
	t.tween_property(dron, "position:x", x, 0.05)


func mesaj(metin: String, renk: Color) -> void:
	mesaj_yazi.text = metin
	mesaj_yazi.add_theme_color_override("font_color", renk)
	mesaj_yazi.modulate.a = 1.0
	if mesaj_tween:
		mesaj_tween.kill()
	mesaj_tween = create_tween()
	mesaj_tween.tween_interval(2.5)
	mesaj_tween.tween_property(mesaj_yazi, "modulate:a", 0.0, 0.6)


func cal(ses: AudioStream) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = ses
	p.volume_db = -6.0
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()


func parlama(hedef: Node3D, renk: Color) -> void:
	# Dronun altında kısa bir ışık parlaması
	var isik := OmniLight3D.new()
	isik.light_color = renk
	isik.light_energy = 4.0
	isik.omni_range = 4.0
	hedef.add_child(isik)
	var t := create_tween()
	t.tween_property(isik, "light_energy", 0.0, 0.6)
	t.tween_callback(isik.queue_free)


func su_damlalari(hedef: Vector3) -> void:
	var damla_mesh := SphereMesh.new()
	damla_mesh.radius = 0.12
	damla_mesh.height = 0.3
	damla_mesh.material = malzeme(Color("5ab4ff"))
	for i in 12:
		var d := MeshInstance3D.new()
		d.mesh = damla_mesh
		add_child(d)
		d.position = dron.position + Vector3(randf_range(-0.3, 0.3), -0.4, randf_range(-0.3, 0.3))
		var bitis := hedef + Vector3(randf_range(-0.6, 0.6), 0.2, randf_range(-0.6, 0.6))
		var t := create_tween()
		t.tween_interval(i * 0.04)
		t.tween_property(d, "position", bitis, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_property(d, "scale", Vector3(1.8, 0.1, 1.8), 0.15)
		t.tween_callback(d.queue_free)


func animasyonlar(delta: float) -> void:
	# Dron süzülür, pervaneler döner
	dron.position.y = YUKSEKLIK + sin(zaman * 2.5) * 0.12
	for p in pervaneler:
		p.rotate_y(30.0 * delta)
	# Alevler titreşir
	for i in yanginlar.size():
		var y: Dictionary = yanginlar[i]
		if y["yaniyor"]:
			var alev: Node3D = y["alev"]
			alev.scale = Vector3(1.0 + sin(zaman * 9.0 + i) * 0.06, 1.0 + sin(zaman * 13.0 + i * 2.0) * 0.12, 1.0 + cos(zaman * 9.0 + i) * 0.06)
	if dolum_halkasi.visible:
		dolum_halkasi.position = Vector3(dron.position.x, 0.12, dron.position.z)


# =====================================================================
#  DÜNYA (3D)
# =====================================================================

func malzeme(renk: Color, parlak := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = renk
	m.roughness = 0.75
	if parlak:
		m.emission_enabled = true
		m.emission = renk
		m.emission_energy_multiplier = 0.5
	return m


func parca(mesh: Mesh, renk: Color, konum: Vector3, ust: Node3D, parlak := false) -> MeshInstance3D:
	mesh.material = malzeme(renk, parlak)
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.position = konum
	ust.add_child(m)
	return m


func silindir(ust_r: float, alt_r: float, boy: float) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = ust_r
	c.bottom_radius = alt_r
	c.height = boy
	c.radial_segments = 32
	return c


func kure(r: float, boy: float = -1.0) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0 if boy < 0 else boy
	return s


func dunyayi_kur() -> void:
	# Gökyüzü / ortam
	var ortam := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = R_DENIZ
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.9, 0.95, 1.0)
	env.ambient_light_energy = 0.3
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	ortam.environment = env
	add_child(ortam)

	# Güneş: yumuşak tek gölge
	var gunes := DirectionalLight3D.new()
	gunes.shadow_enabled = true
	gunes.light_energy = 0.9
	gunes.shadow_blur = 2.0
	add_child(gunes)
	gunes.look_at_from_position(Vector3(4, 10, 6), Vector3.ZERO)

	# Kamera: yukarıdan eğimli, ortografik, sabit
	kamera = Camera3D.new()
	kamera.projection = Camera3D.PROJECTION_ORTHOGONAL
	kamera.size = 21.0
	add_child(kamera)
	kamera.look_at_from_position(Vector3(0, 16, 15), Vector3(0, 0, 0.8))
	kamera.current = true

	# Ada (yeşil üst, kumlu kenar)
	parca(silindir(13.0, 13.6, 1.2), R_ADA_KENAR, Vector3(0, -0.75, 0), self)
	parca(silindir(12.6, 12.6, 0.3), R_ADA, Vector3(0, -0.15, 0), self)

	# Göl
	parca(silindir(GOL_YARICAP + 0.35, GOL_YARICAP + 0.35, 0.06), R_ADA_KENAR, Vector3(GOL_YERI.x, 0.02, GOL_YERI.z), self)
	var gol := parca(silindir(GOL_YARICAP, GOL_YARICAP, 0.08), R_GOL, Vector3(GOL_YERI.x, 0.04, GOL_YERI.z), self)
	(gol.mesh.material as StandardMaterial3D).roughness = 0.15

	# Ağaçlar (koni + küre karışık) ve kayalar
	for i in AGAC_YERLERI.size():
		agac_yap(AGAC_YERLERI[i], i % 2 == 0)
	for i in KAYA_YERLERI.size():
		var k := parca(kure(0.45 + (i % 3) * 0.12), R_KAYA, KAYA_YERLERI[i] + Vector3(0, 0.15, 0), self)
		k.scale = Vector3(1.3, 0.7, 1.0)
		k.rotation.y = i * 1.1

	# Yangınlar
	for yer in YANGIN_YERLERI:
		var kok := Node3D.new()
		kok.position = yer
		add_child(kok)
		var alev := Node3D.new()
		kok.add_child(alev)
		parca(silindir(0.0, 0.65, 1.6), R_ALEV1, Vector3(0, 0.8, 0), alev, true)
		parca(silindir(0.0, 0.45, 1.1), Color("ff5a1f"), Vector3(0.45, 0.55, 0.25), alev, true)
		parca(silindir(0.0, 0.35, 0.9), R_ALEV2, Vector3(-0.4, 0.45, 0.3), alev, true)
		var isik := OmniLight3D.new()
		isik.light_color = Color("ff9a3c")
		isik.light_energy = 0.6
		isik.omni_range = 3.0
		isik.position = Vector3(0, 1.2, 0)
		alev.add_child(isik)
		var yanik := parca(silindir(0.9, 0.9, 0.03), R_YANIK, Vector3(0, 0.02, 0), kok)
		yanik.visible = false
		yanginlar.append({"kok": kok, "alev": alev, "yanik": yanik, "yaniyor": true, "fidan": null})

	# Dron: beyaz gövde, turkuaz üst, dört pervane halkası
	dron = Node3D.new()
	dron.scale = Vector3.ONE * 1.3
	add_child(dron)
	parca(kure(0.45, 0.5), R_BEYAZ, Vector3.ZERO, dron)
	parca(kure(0.3, 0.3), R_DRON, Vector3(0, 0.18, 0), dron)
	parca(kure(0.1), Color("1b2a33"), Vector3(0, 0, -0.42), dron)   # kamera gözü
	var kol := BoxMesh.new()
	kol.size = Vector3(1.6, 0.08, 0.12)
	var kol1 := parca(kol, R_BEYAZ, Vector3.ZERO, dron)
	kol1.rotation.y = PI / 4
	var kol_b := BoxMesh.new()
	kol_b.size = kol.size
	var kol2 := parca(kol_b, R_BEYAZ, Vector3.ZERO, dron)
	kol2.rotation.y = -PI / 4
	for kx in [-0.58, 0.58]:
		for kz in [-0.58, 0.58]:
			var halka := TorusMesh.new()
			halka.inner_radius = 0.32
			halka.outer_radius = 0.4
			parca(halka, R_DRON, Vector3(kx, 0.06, kz), dron)
			var kanat := BoxMesh.new()
			kanat.size = Vector3(0.6, 0.02, 0.08)
			pervaneler.append(parca(kanat, Color("33424a"), Vector3(kx, 0.08, kz), dron))
	parca(kure(0.12), R_GOL, Vector3(0, -0.28, 0), dron)          # su tankı

	# Gölde dolum göstergesi (dronun altında büyüyen mavi halka)
	var halka_mesh := TorusMesh.new()
	halka_mesh.inner_radius = 0.7
	halka_mesh.outer_radius = 0.85
	dolum_halkasi = parca(halka_mesh, Color("bfe6ff"), Vector3.ZERO, self, true)
	dolum_halkasi.visible = false


func agac_yap(yer: Vector3, koni: bool) -> void:
	var a := Node3D.new()
	a.position = yer
	add_child(a)
	parca(silindir(0.12, 0.16, 0.8), R_GOVDE, Vector3(0, 0.4, 0), a)
	if koni:
		parca(silindir(0.0, 0.75, 1.5), R_AGAC, Vector3(0, 1.4, 0), a)
		parca(silindir(0.0, 0.55, 1.1), Color("4fb85c"), Vector3(0, 2.0, 0), a)
	else:
		parca(kure(0.75), Color("4fb85c"), Vector3(0, 1.45, 0), a)


func fidan_yap() -> Node3D:
	var f := Node3D.new()
	var ic := Node3D.new()
	ic.scale = Vector3.ONE * 1.6
	f.add_child(ic)
	parca(silindir(0.05, 0.06, 0.6), R_GOVDE, Vector3(0, 0.3, 0), ic)
	var y1 := parca(kure(0.22, 0.12), R_FIDAN, Vector3(0.18, 0.55, 0), ic)
	y1.rotation.z = -0.5
	var y2 := parca(kure(0.22, 0.12), R_FIDAN, Vector3(-0.18, 0.62, 0), ic)
	y2.rotation.z = 0.5
	parca(kure(0.16), R_FIDAN, Vector3(0, 0.72, 0), ic)
	parca(silindir(0.35, 0.4, 0.08), Color("6b4a32"), Vector3(0, 0.04, 0), ic)
	return f


# =====================================================================
#  ARAYÜZ
# =====================================================================

func panel_stili(alfa := 0.9) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(1, 1, 1, alfa)
	s.set_corner_radius_all(14)
	s.content_margin_left = 14
	s.content_margin_right = 14
	s.content_margin_top = 8
	s.content_margin_bottom = 8
	s.shadow_color = Color(0, 0, 0, 0.15)
	s.shadow_size = 4
	return s


func yazi(metin: String, boyut: int, ust: Node) -> Label:
	var l := Label.new()
	l.text = metin
	l.add_theme_font_size_override("font_size", boyut)
	l.add_theme_color_override("font_color", R_YAZI)
	ust.add_child(l)
	return l


func dugme(metin: String, ust: Node, islev: Callable) -> Button:
	var b := Button.new()
	b.text = metin
	b.focus_mode = Control.FOCUS_NONE   # Space tuşu düğmeye basmasın
	b.add_theme_font_size_override("font_size", 22)
	b.add_theme_color_override("font_color", Color.WHITE)
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_color_override("font_pressed_color", Color.WHITE)
	var normal := panel_stili(1.0)
	normal.bg_color = Color("2fa84f")
	var ustunde := normal.duplicate() as StyleBoxFlat
	ustunde.bg_color = Color("38c25c")
	var basili := normal.duplicate() as StyleBoxFlat
	basili.bg_color = Color("23843d")
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", ustunde)
	b.add_theme_stylebox_override("pressed", basili)
	b.pressed.connect(islev)
	ust.add_child(b)
	return b


func kutu(ust: Node) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", panel_stili())
	ust.add_child(p)
	return p


func arayuzu_kur() -> void:
	var katman := CanvasLayer.new()
	add_child(katman)
	var kok := Control.new()
	kok.set_anchors_preset(Control.PRESET_FULL_RECT)
	kok.mouse_filter = Control.MOUSE_FILTER_IGNORE
	katman.add_child(kok)

	# Üst şerit: sol (su, puan) - orta (süre) - sağ (hedefler, ses)
	var ust := HBoxContainer.new()
	ust.set_anchors_preset(Control.PRESET_TOP_WIDE)
	ust.offset_left = 16
	ust.offset_right = -16
	ust.offset_top = 12
	ust.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.add_child(ust)

	var sol := kutu(ust)
	var sol_liste := VBoxContainer.new()
	sol.add_child(sol_liste)
	su_yazi = yazi("Su: 0/100", 22, sol_liste)
	su_cubuk = ProgressBar.new()
	su_cubuk.max_value = SU_MAX
	su_cubuk.show_percentage = false
	su_cubuk.custom_minimum_size = Vector2(160, 10)
	var cubuk_arka := StyleBoxFlat.new()
	cubuk_arka.bg_color = Color("d6ecfa")
	cubuk_arka.set_corner_radius_all(5)
	var cubuk_dolu := StyleBoxFlat.new()
	cubuk_dolu.bg_color = R_GOL
	cubuk_dolu.set_corner_radius_all(5)
	su_cubuk.add_theme_stylebox_override("background", cubuk_arka)
	su_cubuk.add_theme_stylebox_override("fill", cubuk_dolu)
	sol_liste.add_child(su_cubuk)
	puan_yazi = yazi("Puan: 0", 22, sol_liste)

	var bosluk1 := Control.new()
	bosluk1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bosluk1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ust.add_child(bosluk1)

	var orta := kutu(ust)
	orta.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	sure_yazi = yazi("Süre: 120", 30, orta)

	var bosluk2 := Control.new()
	bosluk2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bosluk2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ust.add_child(bosluk2)

	var sag := kutu(ust)
	sag.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var sag_liste := VBoxContainer.new()
	sag.add_child(sag_liste)
	hedef_yazi = yazi("Yangın: 0/3   Fidan: 0/3", 22, sag_liste)
	ses_dugme = dugme("Ses: Açık", sag_liste, _on_ses)
	ses_dugme.add_theme_font_size_override("font_size", 16)

	# Orta mesaj
	mesaj_yazi = Label.new()
	mesaj_yazi.set_anchors_preset(Control.PRESET_CENTER_TOP)
	mesaj_yazi.offset_top = 120
	mesaj_yazi.offset_left = -400
	mesaj_yazi.offset_right = 400
	mesaj_yazi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mesaj_yazi.add_theme_font_size_override("font_size", 26)
	mesaj_yazi.add_theme_color_override("font_outline_color", Color.WHITE)
	mesaj_yazi.add_theme_constant_override("outline_size", 10)
	kok.add_child(mesaj_yazi)

	# Alt ipucu şeridi
	var alt := CenterContainer.new()
	alt.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	alt.offset_top = -60
	alt.offset_bottom = -12
	alt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kok.add_child(alt)
	var alt_kutu := kutu(alt)
	yazi("WASD / Oklar: Uç    Space: Söndür    E: Fidan dik    Gölde 2 sn bekle: Su doldur    Esc: Menü", 17, alt_kutu)

	# Başlangıç paneli
	baslangic_paneli = orta_panel(kok)
	var b_liste := baslangic_paneli.get_child(0).get_child(0).get_child(0)
	var b_baslik := yazi("Yeşil Dron", 44, b_liste)
	b_baslik.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var b_metin := yazi("120 saniyede 3 yangını söndür ve yerlerine fidan dik!\n\n1) Gölün üstünde 2 sn bekle: su dolar.\n2) Yangının yanına git, Space: söndür (50 su).\n3) Aynı yerde E: fidan dik.", 20, b_liste)
	b_metin.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dugme("Başla", b_liste, _on_basla)

	# Sonuç paneli
	sonuc_paneli = orta_panel(kok)
	var s_liste := sonuc_paneli.get_child(0).get_child(0).get_child(0)
	sonuc_baslik = yazi("", 44, s_liste)
	sonuc_baslik.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sonuc_detay = yazi("", 22, s_liste)
	sonuc_detay.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dugme("Yeniden Başlat", s_liste, _on_basla)
	dugme("Ana Menü", s_liste, _on_menu)
	sonuc_paneli.visible = false


# Ekranı hafif karartan, ortasında beyaz kutu olan panel
func orta_panel(kok: Control) -> Control:
	var perde := ColorRect.new()
	perde.color = Color(0.05, 0.15, 0.1, 0.35)
	perde.set_anchors_preset(Control.PRESET_FULL_RECT)
	kok.add_child(perde)
	var orta := CenterContainer.new()
	orta.set_anchors_preset(Control.PRESET_FULL_RECT)
	perde.add_child(orta)
	var p := kutu(orta)
	p.custom_minimum_size = Vector2(460, 0)
	var liste := VBoxContainer.new()
	liste.add_theme_constant_override("separation", 14)
	p.add_child(liste)
	# Yapı: perde > orta > p > liste
	return perde


func hud_guncelle() -> void:
	su_yazi.text = "Su: %d/%d" % [su, SU_MAX]
	su_cubuk.value = su
	puan_yazi.text = "Puan: %d" % puan
	sure_yazi.text = "Süre: %d" % ceili(kalan)
	hedef_yazi.text = "Yangın: %d/3   Fidan: %d/3" % [sondurulen_sayisi(), fidan_sayisi()]
	if kalan <= 20.0 and oyunda:
		sure_yazi.add_theme_color_override("font_color", Color("c0392b"))
	else:
		sure_yazi.add_theme_color_override("font_color", R_YAZI)


# =====================================================================
#  SESLER (koddan üretilir, dosya yok)
# =====================================================================

const ORNEK_HIZI := 22050

# frekans1 -> frekans2 arası kayan, sönümlenen kısa ton
func ton(f1: float, f2: float, sure: float, dalga := "sin", gurultu := 0.0) -> PackedFloat32Array:
	var n := int(sure * ORNEK_HIZI)
	var veri := PackedFloat32Array()
	veri.resize(n)
	var faz := 0.0
	for i in n:
		var t := float(i) / n
		var f: float = lerp(f1, f2, t)
		faz += f / ORNEK_HIZI
		var s: float
		if dalga == "kare":
			s = 0.5 if fmod(faz, 1.0) < 0.5 else -0.5
		elif dalga == "ucgen":
			s = abs(fmod(faz, 1.0) * 4.0 - 2.0) - 1.0
		else:
			s = sin(faz * TAU)
		if gurultu > 0.0:
			s = s * (1.0 - gurultu) + randf_range(-1.0, 1.0) * gurultu
		var zarf: float = min(1.0, t * 30.0) * pow(1.0 - t, 1.5)
		veri[i] = s * zarf
	return veri


func birlestir(parcalar: Array) -> PackedFloat32Array:
	var sonuc := PackedFloat32Array()
	for p in parcalar:
		sonuc.append_array(p)
	return sonuc


func wav_yap(veri: PackedFloat32Array, ses := 0.6, dongu := false) -> AudioStreamWAV:
	var bayt := PackedByteArray()
	bayt.resize(veri.size() * 2)
	for i in veri.size():
		bayt.encode_s16(i * 2, int(clamp(veri[i] * ses, -1.0, 1.0) * 32767.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = ORNEK_HIZI
	w.stereo = false
	w.data = bayt
	if dongu:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = veri.size()
	return w


func sesleri_uret() -> void:
	ses_dolum = wav_yap(birlestir([ton(300, 700, 0.35, "sin"), ton(700, 1000, 0.2, "sin")]), 0.5)
	ses_sondur = wav_yap(ton(900, 150, 0.6, "sin", 0.7), 0.6)
	ses_fidan = wav_yap(birlestir([ton(523, 523, 0.12, "ucgen"), ton(659, 659, 0.12, "ucgen"), ton(784, 784, 0.25, "ucgen")]), 0.6)
	ses_dugme_tik = wav_yap(ton(1200, 900, 0.06, "sin"), 0.4)
	ses_kazan = wav_yap(birlestir([ton(523, 523, 0.15, "kare"), ton(659, 659, 0.15, "kare"), ton(784, 784, 0.15, "kare"), ton(1047, 1047, 0.45, "kare")]), 0.35)
	ses_kaybet = wav_yap(birlestir([ton(392, 392, 0.25, "kare"), ton(330, 330, 0.25, "kare"), ton(262, 220, 0.6, "kare")]), 0.35)
	ses_uyari = wav_yap(ton(200, 160, 0.18, "kare"), 0.3)

	# Pervane uğultusu: sürekli dönen, kısık, alçak ses
	var n := ORNEK_HIZI  # 1 saniye, döngüde
	var hum := PackedFloat32Array()
	hum.resize(n)
	for i in n:
		var t := float(i) / ORNEK_HIZI
		# Frekanslar 1 saniyede tam tur atacak şekilde seçildi (döngüde çıt sesi olmasın)
		hum[i] = sin(TAU * 110.0 * t) * 0.5 + sin(TAU * 220.0 * t) * 0.25 + sin(TAU * 330.0 * t) * 0.1
		hum[i] *= 0.8 + 0.2 * sin(TAU * 8.0 * t)
	ses_pervane = AudioStreamPlayer.new()
	ses_pervane.stream = wav_yap(hum, 0.12, true)
	ses_pervane.volume_db = -10.0
	add_child(ses_pervane)
