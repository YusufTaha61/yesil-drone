# Modül 9: Godot'da 3D — notlar

Sahne: `scenes/sahne_3d.tscn` (betik: `scripts/sahne_3d.gd`). Ana 2D oyundan ayrı bir deneme sahnesidir; oyunu değiştirmez.

## Sahne ağacı
- Sahne3D (Node3D)
  - Ortam (WorldEnvironment): açık mavi gökyüzü rengi + hafif ortam ışığı
  - Gunes (DirectionalLight3D): gerçek ışık düğümü, gölgeler açık
  - Kamera (Camera3D): (0, 9, 13) konumunda, ~35° aşağı bakıyor
  - Zemin (PlaneMesh 30x30, kuru saman rengi, mat)
  - Gol (CylinderMesh, düz ve yuvarlak, mavi, parlak: pürüzlülük 0.05)
  - Yangin (3 koni: turuncu/kırmızı/sarı, kendi ışığını saçar, titreşir)
  - Agaclar (3 kuru ağaç: kahverengi gövde + soluk sarı taç)
  - Dron (yeşil kutu gövde, mavi su tankı, 4 dönen pervane)
  - Arayuz/Bilgi (Label)

## Su ve yangın nasıl ayrılıyor
- Su: yere yayılmış, düz, yuvarlak, mavi ve parlak (ışığı yansıtır).
- Yangın: dik, sivri koniler, turuncu-kırmızı-sarı, ışık saçar (emission) ve titreşir.

## Kamera ve ışık seçimi
- Kamera: yukarıdan-önden eğik bakış; tüm alan (göl, yangın, ağaçlar, dron) tek karede görünüyor, 2D oyundaki görünüşe yakın.
- Işık: DirectionalLight3D güneş gibi tek yönden geliyor; gölgeler sayesinde dronun yerden yüksekliği anlaşılıyor.

## A/B karşılaştırması (tek değişken: kamera türü)
- A: Perspektif (fov 60) — B: Ortografik (size 16). C tuşu ile değişir.
- Kamera konumu/açısı, ışık ve tüm nesne konumları aynı kalır. P ile sahne durdurulup iki ekran görüntüsü alınır.
- Gözlem 1: _(doldur)_
- Gözlem 2: _(doldur)_

## Denenmeyenler
- GLB model kullanılmadı; her şey Godot'nun hazır şekilleri.
- Sadece Windows'ta, Godot 4.7.2 Forward+ ile denendi. Web/mobil/Compatibility renderer denenmedi.
