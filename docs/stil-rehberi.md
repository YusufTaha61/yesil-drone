# Yeşil Drone: Kısa Stil Rehberi

**Tarz:** Düz renkli (flat), sade 2D çizim. Gradyan, doku ve gölge yok.

**Çizgi:** Ana nesnelerin etrafında koyu yeşil kontur `#144623` (yaklaşık 2-4 px). Arka planda kontur yok.

**Renk paleti**
| Rol | Renk |
|---|---|
| Drone (oyuncu) | Yeşil `#3CB450`, açık yeşil `#8CE68C` |
| Su / göl / su ikonu | Mavi `#2864C8`, açık mavi `#46A0EB`, parlama `#BEE6FF` |
| Arka plan (kuru toprak) | Soluk saman `#C4B880`, koyu tonlar `#A0966A` |
| Koyu detay | Gri `#323237` |

**Kurallar**
1. Oyuncu ve hedefler (göl, ileride ağaçlar) doygun renkli; arka plan soluk ve düşük kontrastlı, böylece hedefler hemen ayrılır.
2. Tüm sprite ve ikonlarda kenarlar şeffaf (PNG, RGBA); arka planda şeffaflık yok.
3. İkonlar gerçek boyutta (32x32) tek bakışta okunmalı: tek şekil, büyük iç detay yok.
4. Boyutlar: ekran 1152x648, drone 128x96, göl 200x120, ikon 32x32.
5. Ses kısa (1 sn'den kısa) ve yumuşak; yalnızca önemli olayda bir kez çalar. Her sesli olayın görsel bir karşılığı da olmalı.
