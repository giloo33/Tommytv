# Plan: efekty walki (Codea, potem Android)

Wersja na Codea: pliki w `codea_ipad/`. Android: przeniesienie później, po akceptacji.

## Zrobione (Codea)

- **BattleCinematic.lua** – scena zwolnienia: start przed zabójczym ciosem (zamach / lot cegły lub butelki), w tłoku (min. 4 postacie), zwolnienie 25%, zoom 1,75x samej areny, krew przy kontakcie, upadek ofiary, winieta i pasy kinowe. Jedna scena na 1,5 min walki.
- **PixelSplat.lua** – pikselowa krew na ekranie (losowy kształt, smugi, kropelki, ściekające krople, blaknięcie). Stara krew na ekranie (PNG `blood_01`–`04`) wyłączona.
- **KnifeBlood.lua** – krew od noża: przy ciosie naszych nożowników (Maczeta, Cwaniak) piksele lecą w stronę cięcia i lądują jako pas krwi na ziemi (ok. długość postaci), znika po ok. 6 s. Butelka: krew leci dalej po paraboli butelki i ląduje jako ścieżka. Kij Kozła: pionowy odprysk w górę (jak po postrzale), znika w powietrzu.
- **BloodSteps.lua** – krwawe ślady stóp: postać, która stanie na plamie krwi, zostawia 7 śladów, które znikają po ok. 3,6 s.


### BerthaBlast (zrobione, Codea)
- Wybuch Berty: ogien rozrzucony w kierunku lotu (zwykle w prawo), gasnie w powietrzu.
- Odlamki w kolorach plomieni (czerwien, pomarancz, braz) leca dalej druga parabola, laduja na ziemi, stygna i znikaja (ok. 3 s).

### EnemyWounds (zrobione, Codea)
- Zywy przeciwnik po krwawym trafieniu (35% szans, maks. 3): czerwona kreska + 2-3 kropki krwi pod nia.
- Po wybuchu Berty / AOE (maks. 3): zoltawe osmalenie z odrobina sadzy.
- Rany ida razem z postacia, znikaja po smierci. Krwawienie i gaz nie dodaja ran.

## Do zrobienia – zapisane, jeszcze NIE wprowadzone

### Krew na ekranie (PixelSplat)
- [ ] Częstotliwość: plama co **45–75 s** walki (teraz 150–210 s): `INTERVAL_MIN = 45`, `INTERVAL_MAX = 75`.
- [ ] **Obrót o dowolny kąt** (0–360°) wokół środka plamy.
- [ ] **Losowe odbicie lustrzane**.
- [ ] Krople mają zawsze ściekać **w dół ekranu**, niezależnie od obrotu plamy.

## Pomysły na później
- Krew na postaciach przy niskim HP.
- Poświata przy ogniu (płonący kosz).
- Przełącznik w opcjach: KREW WL / MNIEJ / WYL.
- Przeniesienie wszystkich efektów na Androida.
