# Yeşil Drone: Varlık Kaynakları ve Lisanslar

| Dosya | Tür | Kaynak | Lisans / kullanım koşulu |
|---|---|---|---|
| assets/sprites/dron.png | Sprite (oyuncu) | Claude (Anthropic yapay zekâ asistanı) Python/Pillow koduyla çizdi, Modül 3 | Proje için özgün üretim; üçüncü taraf içeriği yok, serbestçe kullanılabilir |
| assets/sprites/gol.png | Sprite (hedef: göl) | Claude, Python/Pillow koduyla çizdi, Modül 8 | Aynı şekilde özgün, serbest |
| assets/sprites/su_ikon.png | İkon (HUD, 32x32) | Claude, Python/Pillow koduyla çizdi, Modül 8 | Aynı şekilde özgün, serbest |
| assets/sprites/arka_plan.png | Arka plan (1152x648) | Claude, Python/Pillow koduyla çizdi, Modül 8 | Aynı şekilde özgün, serbest |
| assets/sesler/dolum.wav | Ses efekti (0,55 sn) | Claude, Python/NumPy ile sentezledi (üç yükselen sinüs "blup" sesi), Modül 8 | Özgün sentez, örnek/kayıt kullanılmadı; serbest |

Not: Ödev "hazır bir ses seç" diyor. Bunun yerine kaynağı ve koşulu tamamen belli olan, projeye özel üretilmiş bir ses kullanıldı.

## Görsel ve ses üretim istekleri

1. **Arka plan:** "Stil rehberine uygun, 1152x648, kuruyan bir arazi: soluk saman rengi zemin, biraz daha koyu lekeler ve küçük kuru ot çizgileri. Düşük kontrast, kontur yok; drone ve göl üstünde net ayrılsın."
2. **Göl sprite'ı:** "200x120 şeffaf PNG, oval mavi göl, koyu yeşil `#144623` kontur, içte açık mavi alan ve üç beyazımsı parlama çizgisi. Düz renk."
3. **Su ikonu:** "32x32 şeffaf PNG, mavi su damlası, koyu yeşil kontur, küçük beyaz parlama. Gerçek boyutta okunmalı."
4. **Dolum sesi:** "Yarım saniyelik yumuşak, yükselen üç notalı 'blup' sesi; su dolduğunu anlatsın, rahatsız etmesin."

## Kontroller
- [ ] Şeffaf kenarlar (göl, ikon, drone): oyunda arkalarında kutu görünmüyor.
- [ ] İkon 32x32 gerçek boyutta okunuyor.
- [ ] Göl ve drone arka plandan ayrılıyor.
- [ ] Geçerli dolumda ses bir kez çalıyor; erken çıkışta ve depo doluyken ses yok.
- [ ] Ses kapalıyken dolum, su damlası ikonlarının dolmasından ve mavi parlamadan anlaşılıyor.
