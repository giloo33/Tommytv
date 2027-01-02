# PLAN.md | 2026-12-15
# KierO – plan zmian (ustalenia z Tomkiem). NIC NIE WPROWADZAĆ przed hasłem „wprowadź zmiany”.

## A. Tryb kierowcy

1. **Menu** – grupa DZIAŁANIA: „Wyślij dokumenty”, „Dokumenty”. Grupa „DOKUMENTY I PLIKI” znika.
   Pod NOTATKAMI nowa grupa AUTA z pozycją „Auta” (pkt 15).
2. **Wyślij dokumenty** – nagłówek „Wyślij dokumenty”, wybór: Skan CMR / Fotka Załadunek / Fotka Rozładunek →
   Zrób zdjęcie / Z galerii → na dole Anuluj / Zapisz / Wyślij.
   Zapisz = tylko do Dokumentów; Wyślij = wysyła + zapisuje do Dokumentów.
3. **CMR** – skaner Google (ramka, wykrywanie kartki, wiele stron „+”), czarno‑biały „druk”,
   wynik zawsze JEDEN PDF A4. Z galerii: wybór Oryginał / Skan (oba trafiają do PDF).
   Załadunek/Rozładunek – zwykłe kolorowe zdjęcia z podpisem (imię, nazwisko, data, godzina) jak teraz.
4. **Nazwy plików** – `CMR_` / `LOAD_` / `UNLOAD_` + `I_NAZ_` + `DDMMRR_GGMM`, np. `LOAD_T_ORT_111126_1430`.
   Bez polskich znaków, transliteracja (ł→L, cyrylica→łacinka). Nazwisko <3 liter w całości. Bez profilu – bez inicjałów.
   Kolizja w tej samej minucie → `_2`. Te same nazwy we wszystkich językach.
5. **Limit zdjęć** – napis „max X zdjęć” po sprawdzeniu limitów WhatsApp/Messenger (sprawdzić w oficjalnej pomocy, nie zgadywać).
6. **Niezapisane zmiany** (Anuluj lub domek w trakcie formularza/zdjęć) – pytanie Odrzuć / Zapisz / Wróć.
7. **Kategorie notatek** – 🔴 Auto, 🟡 Notka, ⚪ Inne (kropki: bonus żółta, zaliczka czerwona, biała od Tomka – whitefly.png 48×48).
   Podpisy na przyciskach. Każda kategoria ma status Do zrobienia / Załatwione, kierowca sam wybiera kolor.
   Przegląd notatek: „Sortuj:” + 3 kółka, wybrane z niebieską ramką, drugie kliknięcie wyłącza; łączy się z filtrem dnia.
   Kropka notatki w kalendarzu zostaje niebieska.
8. **Koniec trasy** – przed zamknięciem okno „Coś na następną trasę?” → lista niezałatwionych notatek (wszystkie kategorie,
   filtr kolorów u góry) z kółkami + „+ Nowa notatka” → „Zapisz i zakończ trasę”. Wybrane → lista „Przed wyjazdem”.
9. **Przed wyjazdem** – pokazuje się przy KAŻDYM uruchomieniu aplikacji między trasami oraz po „Start trasy”.
   Odhaczone → „załatwione”. Lista znika po starcie trasy, notatki zostają w Notatkach.
10. **Pulpit – nazwisko** – WIELKIMI literami, ok. +20% (13→16), zmniejszane tylko gdy się nie mieści obok logo.
11. **Domek** – prawy górny róg (lustrzane odbicie „…”) na wszystkich ekranach poza Pulpitem i Rozliczeniami
    (Rozliczenia zostają z „‹ Wróć”). W formularzu – pyta Odrzuć / Zapisz / Wróć.
12. **Kalendarz – zakończone trasy** – kolory zostają (start czerwony, środek beżowy, koniec ciemnoczerwony).
    Dochodzi turkusowa kreska rysowana w kodzie, na wysokości numeru, na prawo: start `●─`, środek `─`, koniec `─┤`, 1 dzień `●┤`.
    Każda komórka osobno. Trwająca trasa bez kresek. Kropki mniejsze, jeden rząd w prawym górnym rogu.
13. **Lista kontrolna** – Profil → „Lista kontrolna”. Plansza „Lista kontrolna / Sprawdź:” ZAWSZE przed startem trasy
    (po „Przed wyjazdem”). Braki → ostrzeżenie z wymienionymi pozycjami, Wróć / Dalej. Zaznaczenia zerują się co trasę.
    Edycja: strzałki ▲▼, domyślne – bez zmiany nazwy, można ukryć/przywrócić; własne – dodaj/edytuj/usuń.
    Domyślne (15, tłumaczone): Prawo jazdy · Dowód osobisty · Paszport (wjazd do UK) · Karta kierowcy (tachograf) · Karta EKUZ ·
    Dowód rejestracyjny (ciągnik i naczepa) · Ubezpieczenie OC / Zielona Karta · Licencja transportowa (wypis) ·
    Świadectwo kwalifikacji (kod 95) · Zaświadczenie A1 / delegowanie · Karty paliwowe · Karty płatnicze i gotówka ·
    Telefon i ładowarka · Leki · Okulary (jeśli wpisane w prawo jazdy)
14. **Język** – przycisk zawsze „🌐 Language · <nazwa w swoim języku>” (globus rysowany), okno wyboru z nagłówkiem „Language”,
    to samo na ekranie powitalnym, stałe miejsce w Profilu.
15. **Auta (kierowca)**
    - Start trasy, kolejność: Przed wyjazdem → Lista kontrolna → **Auto** (rejestracja z podpowiedzią ostatniego/listy, lub nowa)
      → data i stawka z ramką „Ostatnia trasa: od–do · N dni · Stawka · Auto”.
    - Rejestracja zapisywana WIELKIMI literami; porównanie bez spacji i myślników.
    - Menu Auta: lista rejestracji; trwające auto na górze, podświetlone innym kolorem.
      Ekran auta: nagłówek rejestracja, **notatka auta** (zwykłe pole tekstowe, bez kategorii), „Przegląd do”, spis tras
      (trwająca na górze „od – teraz”), kliknięcie → rozliczenie trasy.
    - Pulpit: podłużny przycisk nad „DNI W TRASIE” z rejestracją dużymi literami jak nagłówek. Widoczny też między trasami
      (ostatnie auto) – wejście i edycja. Kliknięcie → zmiana auta: lista aut + „+ Dodaj auto”.
    - Dodaj auto → „Przegląd do”: OK / Pomiń + opcja „Dodaj przypomnienie do kalendarza”.
    - Zmiana auta w trakcie trasy: dzień zmiany domyślnie dziś (można wybrać wcześniejszy dzień trasy), dzień zmiany liczy się do nowego auta.
      Raport trasy liczy całość normalnie; raport auta – tylko jego część („7 z 15 dni (część trasy)”).
    - Rozliczenie trasy: pierwszy wiersz „Rejestracja”. Paragon/PDF: pod nazwiskiem rejestracje oddzielone „ · ”.
    - Przegląd: przy wyborze auta sprawdzenie daty.
      ≤10 dni → pod rejestracją na Pulpicie „UWAGA! KONIECZNY PRZEGLĄD ZA X DNI”.
      Przeterminowany → okno przy wyborze auta: Edytuj przegląd / Pomiń; po Pomiń pod rejestracją „UWAGA! BRAK PRZEGLĄDU!”.
16. **Kopia zapasowa** – eksport wszystkich danych do pliku (udostępnij: Dysk, WhatsApp…) i przywracanie.
17. **Wypłacono** – przy rozliczeniu trasy przycisk „Wypłacono” z datą (kierowca: pieniądze doszły).
18. **Eksport CSV/Excel + nowy czytelny raport PDF** – projekt PDF do akceptacji przed wdrożeniem.

## B. Tryb pracodawcy (osobny etap, po A)

- Brak połączenia z telefonami kierowców – pracodawca sam prowadzi rozliczenia.
- Każdy kierowca = osobny komplet danych; ekrany kierowcy działają na danych wybranego kierowcy.
- **Pulpit „Kierowcy”**: u góry „W trasie: 4 z 7”, „Do wypłaty łącznie”; karty kierowców (Kierowca / Rejestracja / Notatka,
  stan w trasie/w domu, do wypłaty); „+ Dodaj kierowcę”.
- Kliknięcie kierowcy → jego pulpit (jak u kierowcy), nazwisko w prawym górnym rogu, domek → lista kierowców.
  Menu: Pulpit kierowcy · Start/Koniec trasy · Historia tras · Notatki · Podsumowanie/Raporty · Auta.
  BEZ: Wyślij dokumenty, Dokumenty, Lista kontrolna, Przed wyjazdem.
- Start/koniec trasy kierowcy – te same ekrany co u kierowcy (data, stawka, pierwszy/ostatni dzień), z wyborem auta
  (domyślnie przypisane) i ramką „Ostatnia trasa…” z autem.
- Słownictwo: „Wypłacone zaliczki” zamiast „Pobrane zaliczki” (ekrany, raporty, PDF).
- **Wygaś** kierowcę: szary, tylko podgląd, bez startu/końca trasy i wpisów, „Przywróć”.
  **Usuń**: znika z listy, dane zostają w raportach („(usunięty)”).
- **Raporty**: wybór kierowców (Aktywni / Wygaszeni / Usunięci), skróty Wszyscy / Tylko aktywni / Wyczyść,
  wyszukiwarka (nazwisko, rejestracja, notatka) + „Zaznacz widocznych”; okres Od–do / Miesięczne / Kwartalne / Roczne;
  suma + tabela kierowców (kliknięcie → raport kierowcy); sortowanie Nazwisko / Zarobki / Bonusy / Zaliczki / Dni w trasie
  (niebieska ramka, drugie kliknięcie odwraca); zapamiętanie wyboru; PDF (firma, okres, kierowcy) + CSV.
- **Auta/Pojazdy u pracodawcy**: lista aut, „Przegląd do” (opcjonalnie), przypisanie do kierowcy; nowa rejestracja
  wpisana przy kierowcy sama trafia do listy aut.
- Profil pracodawcy: nazwa firmy, Language, waluta, przełącznik Kierowca / Pracodawca.
- **Zakup**: produkt `employer_version` (cena w Play Console). Bez zakupu 1 kierowca, od 2. zakup.
  Zakup pracodawcy odblokowuje też pełny tryb kierowcy.

- **Stawka**: kierowca wpisuje ją przy każdej trasie (pole puste, ostatnia stawka tylko w ramce „Ostatnia trasa”).
  Pracodawca też wpisuje, ale w pustym polu ma podpowiedź „ostatnio: 360,00 zł” – kliknięcie podpowiedzi ją wstawia.
- **Przegląd u pracodawcy**: 10 dni przed terminem (lub po terminie) ramka na górze pulpitu „Kierowcy”:
  rejestracja + termin (+ kierowca). Kliknięcie → Edytuj / Ignoruj / Przypominaj.
  Ignoruj = ramka tego auta znika do zmiany daty przeglądu; Przypominaj = znika teraz, wraca przy pierwszym uruchomieniu następnego dnia.

- **Przegląd u kierowcy**: napis pod rejestracją na Pulpicie (KONIECZNY PRZEGLĄD ZA X DNI / BRAK PRZEGLĄDU) jest klikalny –
  te same opcje Edytuj / Ignoruj / Przypominaj co u pracodawcy.

## C. Zebrane pomysły (16.12.2026) – czekają na „wprowadź zmiany”
- **Tryb pracodawcy (część B)** na razie bez zakupu w Google Play – wszystko odblokowane;
  `employer_version` podłączymy później.
- **Nagłówek w oknie dnia** (dotknięcie dnia w kalendarzu na Pulpicie), nad przyciskami bonus/zaliczka/inne/notatka:
  - dzień zakończonej trasy: „Trasa zakończona” / „01.01.2026 – 05.01.2026” / „Dni w trasie: 20”
  - dzień trwającej trasy: „Trasa trwa” / „03.12.2026 –” / „Dni w trasie: 13”
  - dzień bez trasy: „Dzień wolny”
  - kliknięcie nagłówka trasy otwiera rozliczenie tej trasy (jak w Historii tras).
- **Pulpit, kafelek ZAROBIONE bez trasy**: zamiast „—” napis „NIE ZARABIASZ”.

## D. Rachunki i poprawki (15.12.2026) – wprowadzone w v7
- Suma zarobiona (dniówki + bonusy − potrącenia) osobno od „Do wypłaty” (− zaliczki + koszty do zwrotu): pulpit, okno Zarobione, rozliczenie, PDF, podsumowania, raporty, CSV.
- Dodatkowe koszty: Koszt do zwrotu / Twój koszt / Potrącenie (u pracodawcy: Zwrot dla kierowcy / Potrącenie). Stare „+” = koszt do zwrotu, „−” = potrącenie. Kafelek „KOSZTY”.
- Okienka zamykane dotknięciem tła (z wpisanymi danymi: Odrzuć / Zapisz / Wróć).
- „Dziś” w kalendarzach wyboru daty i na pulpicie.
- Start trasy: najpierw data; „Przed wyjazdem” i lista kontrolna tylko gdy start nie wcześniej niż 3 dni przed dziś; lista „Przed wyjazdem” znika tylko po prawdziwym starcie.
- Notatki: hurtowe usuwanie.

## E. v9 (15.12.2026) – wprowadzone
- „Będzie dzień trasy: N” przy przyszłych dniach trwającej trasy.
- „Coś na następną trasę?”: Dodaj wpis (żółty) / Wybierz notatki / Nie, zakończ trasę.
- „✓ Dokument wysłano” po powrocie z udostępniania; „Wysłano dd.mm, gg:mm” w spisie.
- CMR i fotki: bez Start trasy, filtr CMR / Załadunek / Rozładunek.
- Menu: „Wyślij CMR i fotki”, „CMR i fotki”; AUTA → Dokumenty (dokumenty kierowcy, tylko nazwy i daty ważności, przypomnienie 30 dni).

## F. Wersja 10 (zrobione)
- Dokumenty i lista kontrolna: pomarańczowa ramka informacji (jak sobota/niedziela), ciemny, pogrubiony, wyśrodkowany tekst.
- Auto: węższa notatka + kafelek „Przejechane dni:” (suma dni tras tym autem).
- Pasek pod kalendarzem: notatka z ikoną notatki (PNG), nie niebieska kropka.
- Pulpit: przesunięcie palcem w górę chowa kalendarz i pokazuje 3 duże kafle: SKAN CMR, FOTKA ZAŁADUNEK, FOTKA ROZŁADUNEK; w dół (lub uchwyt) wraca kalendarz. Start aplikacji zawsze z kalendarzem; po zapisie/wysyłce powrót do kafli.

## G. Pracodawca – zmiany (16.12.2026) – wprowadzone w v11
- Licencja na razie wspólna (`full_version`), osobny zakup pracodawcy później.
- **Dodawanie / edycja kierowcy**: usuwamy wpisywanie rejestracji. Zamiast pola – przycisk „Dodaj auto”,
  który otwiera spis aut firmy (ten sam co w menu Auta); wybór auta przypisuje je kierowcy.
  Na karcie kierowcy przycisk „Usuń kierowcę”.
- **Karty paliwowe** (nowość): w menu FIRMA obok Aut – lista kart. Każda karta ma własną nazwę
  (np. „DKV 1”, „Orlen 3”), bez numerów. Kartę przypisuje się do kierowcy (jak auto).
  Przy kierowcy przycisk „Dodaj kartę” – opcjonalny; bez wyboru kierowca nie ma karty.
  Na ekranie kart pomarańczowa ramka (jak w Dokumentach): „Nazwij kartę po swojemu, np. „DKV – Jan” albo „Orlen 3”.
  Nie wpisuj numeru karty ani PIN-u – telefon może się zgubić, a te dane mogłyby trafić w niepowołane ręce.”
- Karta jest tylko u jednego kierowcy naraz. Wybór karty, którą ma inny kierowca → okno
  „KARTA PRZYPISANA DO INNEGO KIEROWCY” (+ imię i nazwisko tego kierowcy) z przyciskami
  „Przenieś do tego kierowcy” (karta znika u poprzedniego) i „Wróć”.
- Kierowca może mieć kilka kart.
- **Pulpit kierowcy u pracodawcy**: pod paskiem AUTO (rejestracja) taki sam cienki pasek KARTY:
  1 karta → jej nazwa; więcej → „Liczba kart: ×N”. Kliknięcie → wybór/dodanie kart. Potem dni w trasie, zarobki itd.
- **Ważność karty**: pracodawca ustawia datę ważności (opcjonalnie), przypomnienie jak w Dokumentach u kierowcy
  (30 dni przed końcem: Edytuj datę ważności / Usuń / Ignoruj, wpis w kalendarzu).
- Kierowca w firmie = auto + karta paliwowa (opcjonalnie) + trasy.
- Bez zmian: panel kierowcy, bonus / zaliczka / notatka, koszty „Zwrot dla kierowcy” (firma oddaje, dopłacasz)
  i „Potrącenie” (odejmujesz od pensji) – bez „innego” kosztu u pracodawcy. Historia, notatki, przegląd – do sprawdzenia.

## H. Poprawki techniczne (16.12.2026) – wprowadzone w v11
- **Raporty (pracodawca)**: usunąć szary napis „Sortuj” – od razu przyciski Nazwisko / Zarobki / Bonusy / Zaliczki / Dni w trasie.
- **Pulpit – panel szybkich zdjęć**: kropkowaną linię i uchwyt ze strzałką obniżyć o ok. 15 pikseli.
- **Auta (kierowca) – hurtowe usuwanie**: pod „+ Dodaj auto” przycisk „Usuń auta” → tryb zaznaczania jak w Notatkach
  (kółka przy autach, Zaznacz wszystkie / Odznacz, Anuluj, „Usuń (N)”), potwierdzenie „Usunąć N aut?”
  „Auta znikną z listy. Rozliczenia tras zachowają rejestrację.” Pojedyncze „Usuń auto” w widoku auta zostaje.
- **Notatka → „Przed wyjazdem”**: po „Zapisz” nowej notatki (z kalendarza i z Notatek) okno z pomarańczową ramką
  (jak w Dokumentach): „Dodać tę notatkę do listy „Przed wyjazdem”? Przypomnimy Ci o niej przed następną trasą.”
  Przyciski „Nie, tylko notatka” / „Tak, dodaj”. Tak → notatka od razu trafia na listę „Przed wyjazdem”;
  przy końcu trasy („Coś na następną trasę?”) jest już na liście, można dołożyć inne notatki. Notatka zostaje też w kalendarzu.
- **Okna przy uruchomieniu aplikacji** (zmiana decyzji: zostają osobne okna, bez wspólnej listy), kolejność:
  1. dokumenty z kończącą się ważnością – każdy osobne okno (Edytuj datę ważności / Usuń / Ignoruj) – jak teraz;
  2. NOWE: przegląd aut – osobne okno dla KAŻDEGO auta z listy z kończącym się / minionym przeglądem
     (10 dni przed), także auta nieużywanego teraz; przyciski Edytuj przegląd / Ignoruj / Przypominaj
     (bez „Usuń” – auto usuwa się w Auta → auto → Usuń auto; trasy zostają z rejestracją);
  3. notatki „Przed wyjazdem” (tylko między trasami) – zaznaczanie i usuwanie, jak teraz.
- **Wybór auta przy Start trasy**: auto z ostrzeżeniem o przeglądzie ma czerwoną ramkę wokół pola
  (jak zielona ramka dnia w kalendarzu).
- **Notatki na następną trasę przy dopisywaniu trasy wstecz**: teraz trasa dodana z datą startu w przeszłości
  („Czy trasa trwa nadal?” → „Nie, wybierz koniec trasy”) nigdy nie pyta „Coś na następną trasę?”.
  Zmiana: pytamy, gdy koniec trasy jest dziś lub do 3 dni wstecz (ta sama reguła co przy starcie)
  i nie ma późniejszej trasy.

## I. Poprawki po v11 (16.12.2026) – wprowadzone w v13
- **Dokumenty (kierowca)**: pole dokumentu z kończącą się / minioną ważnością – czerwona obwódka (jak w kartach / wyborze auta);
  napis „Ważny do …” + „Ważność kończy się za X dni” zostaje.
- **Auta (kierowca, lista kafelków)**: auto z kończącym się / minionym przeglądem – czerwona obwódka
  + napis obok rejestracji „Kończy się przegląd za X dni” / „BRAK PRZEGLĄDU!” (dolny wiersz „2 trasy · w trasie” zostaje).
  To samo w menu Auta u pracodawcy (ten sam wygląd co lista Kart).
- **Pracodawca – lista kierowców**: przy zielonym „● W trasie” dopisać liczbę dni: „W trasie · X dni”.
- **Nazwa „Karty paliwowe” → „Karty”** (paliwowe i inne): menu FIRMA, ekran, formularz kierowcy, ramka z informacją.
- **Pracodawca – pulpit „Kierowcy”**: w czerwonych paskach ostrzeżeń (obecnie tylko przegląd aut) także karty
  z kończącą się ważnością: nazwa karty + „ważność za X dni” + kierowca.
- **Pracodawca – pulpit kierowcy**: pod paskiem KARTY czerwony napis jak pod AUTO, gdy karta kierowcy traci ważność
  („UWAGA! KARTA DKV – WAŻNOŚĆ ZA X DNI”; przy kilku kartach ta, która kończy się najszybciej). Zasada: data ważności
  widoczna wszędzie, gdzie pojawia się karta / auto, jeśli się kończy.
- **Raporty (pracodawca) – wybór kierowców** (rozwijana lista „Kierowcy 2 z 2”): przy kierowcach tylko imię i nazwisko,
  usunąć szare rejestracje (wychodzą poza ramkę i są zbędne). Reszta raportów bez zmian.

## J. Nowy pulpit pracodawcy (16.12.2026) – wersja C wprowadzona w v12 (na próbę)
- Górna połowa: logo + nazwa firmy; pasek „W trasie: X z Y” / „Do wypłaty”; pod nim siatka kafelków kierowców
  5 × 3 (do 15 kierowców), na kafelku inicjały (np. „ŁB”). Puste miejsca – przezroczyste kafelki.
- Dolna połowa: kalendarz miesiąca (jak wszędzie).
- 1. dotknięcie kafelka: zaznacza kierowcę, kalendarz pokazuje jego trasy (start/środek/koniec, kolory jak u kierowcy).
  2. dotknięcie tego samego kafelka: wejście do pulpitu tego kierowcy (jak teraz z listy).
- Kolory kafelków: odcienie jednego koloru pasujące do całości (do ustalenia).
- Menu pracodawcy: pierwsza pozycja „Pulpit” (nowy ekran), potem „Kierowcy” (obecna lista). Domek w prawym górnym rogu
  (u kierowcy w trybie pracodawcy) prowadzi do nowego Pulpitu. Makiety A/B/C: store/mockups/pulpit_pracodawcy_ABC.png.
- v12: „Pulpit firmy” = pierwszy ekran i pierwsza pozycja menu FIRMA; kafelki C (imię + litera nazwiska,
  pasek stanu, „W trasie · X dni”); pasek „UWAGA! Przeglądy i ważność: N” → lista Kierowcy; dotknięcie liczników
  → lista Kierowcy; ponad 15 kierowców → napis „+N – pełna lista w Kierowcy”.

## K. Pulpit firmy – strony po 9 kierowców (16.12.2026) – wprowadzone w v13
- Kafelki 3 × 3 (9 kierowców) zamiast 3 × 5 – więcej miejsca na kalendarz i pasek wpisów pod nim.
- Gdy jest 9 kierowców, pojawia się druga strona (9 nowych pustych miejsc); kolejne strony analogicznie.
- Przewijanie palcem w lewo / prawo między stronami; pod kafelkami małe kółko ze strzałką (w prawo / w lewo)
  pokazujące, że jest następna / poprzednia strona.
- Obszar kafelków oddzielony od kalendarza kropkowaną linią (jak na pulpicie kierowcy nad panelem zdjęć).
- Dotknięcie pustego kafelka → „Nowy kierowca” (formularz dodawania).
- Bez strzałki przy nazwie firmy – wystarczy mała strzałka (kółko) pod kafelkami, tuż nad kropkowaną linią.
- **Widok kalendarza na pulpicie firmy**: wybrany widok (tydzień / tydzień trasy / miesiąc) zostaje przy przełączaniu
  kierowców, aż do zmiany (teraz każdy kierowca wczytuje swój widok).
- **Pasek „UWAGA! Przeglądy i ważność: N”** → zamiast listy Kierowców nowe okno „Ostrzeżenia” z listą wszystkich
  przeglądów aut i kart z kończącą się ważnością (rejestracja / nazwa karty, „za X dni” / minął, kierowca).
  Dotknięcie pozycji → okno edycji (przegląd: Edytuj / Ignoruj / Przypominaj; karta: Edytuj datę ważności / Usuń / Ignoruj),
  potem powrót do listy; „Wróć” → pulpit firmy.

## L. Pracodawca – kierowcy, raporty, nowe „Trasy” (16.12.2026) – wprowadzone w v13
- **Kierowcy (lista)**: pod listą przycisk „Usuń kierowcę” → zaznaczanie kółkami (jak w Notatkach/Autach) → „Usuń (N)”
  → pytanie „Usunąć też historię tras z raportów?”:
  - „Nie, zostaw w raportach” – kierowca znika z listy i kafelków (nie da się go wybrać ani zacząć trasy),
    jego trasy, sumy i dane zostają w raportach (oznaczony „(usunięty)”);
  - „Tak, usuń wszystko” – kierowca i wszystkie jego trasy/wpisy znikają na stałe.
- **Raporty / Podsumowanie**: pod przyciskami eksportu (PDF, CSV/Excel) dodatkowy przycisk „Wróć” (domek bywa mylący).
- **Nowa pozycja menu FIRMA „Trasy”**: wszystkie trasy wszystkich kierowców na kafelkach.
  - Na górze trwające trasy („● W trasie”), niżej zakończone od najnowszej do najstarszej.
  - Kafelek: nazwisko i imię (+ „● W trasie”), pod spodem rejestracja (+ notatka auta), po prawej daty trasy
    (start – koniec / start – teraz) i liczba dni. Bez kwot (kwoty są w raportach).
  - Dotknięcie → rozliczenie tej trasy (jak w Historii tras), „Wróć” → Trasy.
  - Sortowanie: Data / Kierowca / Rejestracja (jak w Raportach, drugie dotknięcie odwraca kolejność).

## M. Jedno okno ostrzeżenia ważności dla wszystkiego (16.12.2026) – wprowadzone w v14
Dotyczy kart, dokumentów kierowcy i przeglądów aut, u kierowcy i u pracodawcy. Okno jest takie samo przy uruchomieniu aplikacji i z listy „Ostrzeżenia”.
Przyciski (od góry):
1. **Edytuj datę ważności**: kalendarz, nowa data przedłuża ważność (ostrzeżenie znika, jeśli data jest dalej niż próg).
2. **Ignoruj**: nic nie zmienia, ostrzeżenie dalej wisi (na liście i przy następnym uruchomieniu). Przy uruchomieniu przechodzi do następnego okna.
3. **Usuń ostrzeżenie**: karta, dokument lub auto zostaje razem z datą, znika tylko ostrzeżenie (właściciel/kierowca wie i nic z tym nie robi). Ostrzeżenie wraca dopiero po zmianie daty ważności.
4. **Wróć**: nic nie robi, wraca do listy „Ostrzeżenia” (przy uruchomieniu działa jak Ignoruj).
- Usunięcie karty / auta / dokumentu już nie w tym oknie, tylko w ich ekranach (z pytaniem „Na pewno?”).
- Pierwsza zmiana w menu pracodawcy.

**Doprecyzowanie M (16.12.2026):** okno z przyciskami zostaje (Edytuj datę ważności · Ignoruj · Usuń ostrzeżenie · Wróć). „Edytuj datę ważności” otwiera to samo okno, co Auta → auto → „Przegląd do” → Edytuj: kalendarz z datą, kółko „Dodaj przypomnienie do kalendarza”, na dole Pomiń / OK. To samo okno dla kart, dokumentów i aut (u kierowcy i u pracodawcy), po OK powrót do listy „Ostrzeżenia”.

## N. Pracodawca – przyciski Wróć i wspólne ostrzeżenie (16.12.2026) – wprowadzone w v14
1. **Wróć na każdym ekranie menu pracodawcy**: duży przycisk na samym dole (pod pozostałymi), wraca do Pulpitu firmy.
   - Auta: pod „+ Dodaj auto” (i „Usuń auta”).
   - Karty: pod „+ Dodaj kartę”.
   - Trasy: na dole, lista tras nad nim przewijana (przy dużej liczbie tras).
   - Kierowcy: pod „+ Dodaj kierowcę” / „Usuń kierowcę”, lista kierowców nad nim przewijana.
2. **Kierowcy – jedno wspólne ostrzeżenie**: zamiast kilku pasków jeden pod drugim (każdy przegląd i każda karta osobno) jeden pasek jak na Pulpicie firmy: „⚠ UWAGA! Przeglądy i ważność: N ›”, który otwiera listę „Ostrzeżenia”.

## O. Szczegóły zarobków trasy (16.12.2026) – wprowadzone w v14 (u kierowcy i u pracodawcy)
- Pulpit firmy → kierowca → dotknięcie kafelka ZAROBIONE: obecne okno z opisem wypłaty zostaje. Obok „Wróć” dochodzi drugi, dłuższy przycisk **Szczegółowo**.
- „Szczegółowo” otwiera podgląd na cały ekran (tylko do czytania):
  1. Na górze trasa: start – dziś/koniec, dni w trasie, stawka, rejestracja.
  2. Lista wszystkich wpisów trasy jeden pod drugim, po kolei według daty: data · kolorowa kropka (bonus, zaliczka, koszt do zwrotu, twój koszt, potrącenie – kolory jak w kalendarzu) · nazwa/opis · kwota (+ / –). Np. 5 bonusów, 3 zaliczki i potrącenia – każdy osobno.
  3. Na dole podsumowanie szczegółowe: dniówki, bonusy razem, potrącenia razem, suma zarobiona, zaliczki, koszty do zwrotu, do wypłaty.
  4. Długa lista się przewija; na dole „Wróć”.

## P. Stała reguła ramek po „Usuń ostrzeżenie” (16.12.2026) – wprowadzone w v15
- „Usuń ostrzeżenie” zdejmuje tylko wyskakujące okna, pasek „UWAGA!” i pozycję na liście „Ostrzeżenia”.
- Czerwona ramka z napisem dalej świeci w spisach: Auta (lista i widok auta), Karty, Dokumenty – dopóki termin jest bliski lub minął. Gaśnie dopiero po zmianie daty na poprawną.
- Jedna wspólna reguła dla aut, kart i dokumentów.

## Q. „Szczegółowo” także w rozliczeniu trasy (16.12.2026) – WPROWADZONE v16
- Droga: pulpit kierowcy (też kierowca wybrany u pracodawcy) → kalendarz → dzień ze starej trasy (1. dotknięcie zaznacza, 2. otwiera okno) → górny przycisk „Trasa zakończona” → ekran „Rozliczenia” tej trasy.
- Na dole rozliczenia (pod „Eksport do PDF”) przycisk **Szczegółowo**.
- Otwiera ten sam podgląd co z ZAROBIONE, ale dla tej trasy: daty start – koniec, dni, stawka, rejestracje; wszystkie bonusy, zaliczki, koszty i potrącenia po kolei według daty (kropka koloru, opis, kwota); na dole pełne podsumowanie do „Do wypłaty” (z kwotą wypłaconą, jeśli była).
- Ta sama reguła wszędzie, gdzie otwiera się rozliczenie trasy (Historia tras, Trasy u pracodawcy, Auta → trasa).

## R. Nowe menu „Rozliczenia” u pracodawcy (16.12.2026) – WPROWADZONE v16
- „Trasy” zostają bez zmian (wszystkie trasy według daty, sortowanie, dotknięcie → rozliczenie z przyciskiem „Szczegółowo” z sekcji Q).
- Dodatkowa pozycja w menu FIRMA: **Rozliczenia** – same rozliczenia wszystkich kierowców.
- Kafelek jak w „Historii tras” kierowcy: kierowca + rejestracja, daty, „Dni w trasie: X”, niebieskie pole SUMA DO WYPŁATY / POZOSTAŁO ze statusem wypłaty.
- Kolejność zawsze: trwająca trasa na górze, potem od najnowszej do najstarszej na dole.
- Długa lista: przewijanie palcem + widoczny suwak po prawej.
- Dotknięcie → rozliczenie tej trasy (z „Szczegółowo”); Wróć → z powrotem do listy Rozliczeń. Na dole duży „Wróć” do Pulpitu firmy.

## S. Pierwszy start od nowa + „Resetuj” (16.12.2026) – wprowadzone w v15 (próbnie)
**Resetuj** (Profil, na dole, u kierowcy i pracodawcy): kasuje WSZYSTKO i uruchamia aplikację od pierwszego startu. Po wciśnięciu ostrzeżenie (zwykłym językiem):
   - **Zacząć od nowa?** Wszystko, co zapisałeś w KierO, zostanie usunięte z telefonu: trasy i rozliczenia, notatki, auta, dokumenty, karty i kierowcy, a także Twoje ustawienia. Tego nie da się cofnąć. Jeśli chcesz zachować dane, najpierw zrób kopię zapasową w Profilu.
   - Przyciski: **Wróć** · **Usuń wszystko i zacznij od nowa** (+ drugie potwierdzenie „Na pewno?”).
   - Zakup pełnej wersji zostaje (jest w Google Play, nie w danych aplikacji).

**Język przy pierwszym starcie**: bez wyboru – aplikacja czyta język telefonu (Android przekazuje ustawienia regionalne do aplikacji). Jeśli tego języka nie ma wśród 14 tłumaczeń → angielski. Zmiana później w Profilu (Language). Waluta domyślnie z kraju telefonu (jak dotąd w Profilu).
   - Pierwszy ekran po logo: pokazuje wybrany automatycznie język (np. „Language: Polski”) z przyciskiem **Zmień język** (lista 14 języków) i przyciskiem **Dalej**. Pod spodem mała notatka: „Język zmienisz później w Profilu”. Potem okno informacyjne.

**Pierwszy start:**
1. Okno informacyjne (jedno, mieści się na ekranie) + przycisk **OK**. Projekt tekstu:
   - **Drogi kierowco!** KierO zrobił kierowca dla kierowców. Z moich lat za kierownicą zebrałem tu sprawy, które w trasie zawsze trzeba mieć pod ręką: dniówki, bonusy, zaliczki, koszty, notatki, auta, dokumenty i zdjęcia CMR. Traktuj KierO jak swój notatnik trasy.
   - **Drogi pracodawco!** KierO pomoże Ci pilnować podstawowych spraw Twoich kierowców: tras, dniówek, zaliczek, wypłat, aut i kart.
   - **Twoje dane są tylko Twoje.** Aplikacja nikogo nie śledzi i nigdzie nie wysyła danych bez Twojej zgody – wychodzi tylko to, co sam udostępnisz (np. zdjęcia CMR, załadunku i rozładunku).
2. Wybór roli: dwa osobne duże „batony” – **KIEROWCA** (jasnoniebieski) i **PRACODAWCA** (jasnożółty), czarne napisy, drukowane litery.
3. Jeden formularz na jednym ekranie (bez kroków jeden po drugim):
   - kierowca: Imię, pod spodem Nazwisko, przycisk Dalej / Rozpocznij,
   - pracodawca: Imię, Nazwisko i Nazwa firmy na jednym ekranie; nazwa firmy wyświetla się na Pulpicie firmy (jak teraz).

## T. Rozdzielenie trybów Kierowca / Pracodawca – dwie licencje (16.12.2026) – WPROWADZONE v27
Dziś: jedna licencja `full_version` (9,99, 14 dni próby) i wolne przełączanie trybu w Profilu („Tryb: Pracodawca / Kierowca”).
Propozycja:
1. Dwa produkty w Google Play (Zarabianie → Produkty w aplikacji):
   - `full_version` – **KierO Kierowca**, 9,99 (już jest),
   - `employer_version` – **KierO Pracodawca**, 19,99 (nowy; odblokowuje też tryb kierowcy).
2. Próba 14 dni dotyczy trybu wybranego przy pierwszym starcie.
3. Przełącznik w Profilu zostaje, ale drugi tryb jest zablokowany, dopóki nie jest kupiony: dotknięcie → okno „Tryb pracodawcy” – krótki opis co daje (kierowcy, trasy, rozliczenia, raporty, auta, karty) + cena z Google Play (19,99) + przyciski **Kup** / **Wróć**. Po zakupie przełączenie działa od razu.
4. Kierowca po 14 dniach bez zakupu: jak dziś – ekran zakupu (dane zostają).
5. Pracodawca po 14 dniach bez zakupu: ekran zakupu 19,99 (dane zostają).
6. Kod dla recenzentów Google odblokowuje oba tryby.
Pytania:
- a) USTALONE: pierwsze dotknięcie „Tryb: Pracodawca” → okno: „Dostajesz 7 dni trybu pracodawcy za darmo. Potem tryb zostanie zablokowany – możesz go kupić za 19,99.” [Rozpocznij 7 dni] [Wróć]. Licznik 7 dni osobny (zapisany w license.json obok próby kierowcy, ochrona przed cofaniem zegara jak teraz). Po 7 dniach: dane pracodawcy zostają, wejście tylko po zakupie. „Resetuj” nie zeruje liczników prób (license.json zostaje).
- b) USTALONE: kierowca, który kupił 9,99, za tryb pracodawcy płaci pełne 19,99 (bez dopłat, bez trzeciego produktu).
- c) USTALONE: zakup pracodawcy (19,99) odblokowuje też tryb kierowcy – bez osobnej informacji o tym w aplikacji.
- Propozycja do T (pierwszy start, wybór roli): oba batony widoczne, pod każdym mała informacja o cenie:
  - **KIEROWCA** – „14 dni za darmo, potem 9,99 jednorazowo”,
  - **PRACODAWCA** – „7 dni za darmo, potem 19,99 jednorazowo”.
  Ceny z Google Play (waluta kraju). Ten sam opis w Profilu przy przełączniku trybu. Czeka na decyzję.
- Symulacja (16.12.2026): kierowca w 2. dniu próby (zostało 12 dni) włącza tryb pracodawcy:
  - okno 7 dni → [Rozpocznij 7 dni]; od tej chwili dwa niezależne liczniki: kierowca 12 dni, pracodawca 7 dni,
  - dane obu trybów są osobne (trasy kierowcy ≠ kierowcy firmy) – przełączanie niczego nie kasuje,
  - po 7 dniach bez zakupu pracodawca blokuje się, tryb kierowcy działa do końca swoich 14 dni (i odwrotnie),
  - zakup 19,99 w czasie próby kierowcy odblokowuje oba tryby; zakup 9,99 nie rusza próby pracodawcy.
  - USTALONE: aplikacja startuje w ostatnio używanym trybie; gdy ten tryb jest zablokowany, a drugi działa →
    ekran zakupu z dodatkowym przyciskiem „Przejdź do trybu kierowcy / pracodawcy” (żeby nie utknąć).
  - USTALONE: w Profilu oba liczniki, np. „Kierowca: 12 dni próby · Pracodawca: 7 dni próby” / „kupione”.
- T: w v15 tylko ekran wyboru roli z cenami (14 dni / 9,99 i 7 dni / 19,99). Rozdział licencji i 7 dni pracodawcy – jeszcze nie (cena 19,99 na razie wpisana na stałe, produkt employer_version trzeba utworzyć w Play Console).
- v27 WPROWADZONE: KierOBilling.java obsługuje `full_version` i `employer_version` (ceny obu z Google Play),
  osobne 7 dni pracodawcy w license.json (empFirst), okno „Rozpocznij 7 dni”, ekran zakupu trybu pracodawcy,
  przycisk „Przejdź do trybu kierowcy/pracodawcy”, w Profilu baton z oboma licznikami (obie role),
  kod dostępu odblokowuje oba tryby. W Play Console trzeba utworzyć produkt `employer_version` (19,99 zł).

## U. Notatki – poprawki (16.12.2026) – WPROWADZONE v16
1. **Okno „Przed wyjazdem”** (przy starcie aplikacji i przy starcie trasy): dziś dotknięcie notatki od razu ją odhacza i notatka znika z listy (łatwo przypadkiem). Ma być: dotknięcie tylko zaznacza (ptaszek, można odznaczyć), notatka zostaje na liście. Dopiero po **Dalej / OK** zaznaczone znikają (zrobione) i już się nie pokazują; niezaznaczone zostają na następny raz.
2. **Usunąć pole „Temat”** przy dodawaniu/edycji notatki (przy wpisywaniu coś się zawiesza; pole niepotrzebne). Zostaje sama treść notatki.
   - Na listach (Przegląd notatek, okno dnia, przypomnienia w kalendarzu) zamiast tematu pokazujemy początek treści: ok. 12 znaków + „…”.
   - Stare notatki z tematem: temat dopisujemy na początek treści (nic nie ginie).

## V. Start trasy bez dat w przyszłości (16.12.2026) – WPROWADZONE v16
- Błąd logiczny: trasę można zacząć w przyszłości (np. pojutrze), ale nie można jej zakończyć (kalendarz końca nie pozwala wybrać daty).
- Poprawka: w kalendarzu „Start trasy” dni po dzisiejszym są zablokowane (wyszarzone). Domyślnie dziś.
- Zostaje: start dziś i koniec dziś (trasa 1-dniowa); start w przeszłości (uzupełnianie starych tras, np. cały rok wstecz → pełna rozpiska zarobków) – POTWIERDZONE, zostaje.
- Pracodawca: ta sama reguła przy starcie trasy kierowcy.
- Istniejące „zaplanowane” trasy z datą w przyszłości: nadal działają (zaczną się same w swoim dniu).

## W. Wygląd okna informacyjnego pierwszego startu (16.12.2026) – WPROWADZONE v16
- Okno „Drogi kierowco / Drogi pracodawco / Twoje dane są tylko Twoje”: wszystko wyśrodkowane.
- USTALONE: same nagłówki drukowanymi literami (DROGI KIEROWCO!, DROGI PRACODAWCO!, TWOJE DANE SĄ TYLKO TWOJE.), tekst pod nimi zwykłymi literami; wszystko wyśrodkowane.
- Ekran wyboru trybu: baton **KIEROWCA** w tym samym kolorze co dzisiejszy dzień w kalendarzu (jaskrawy niebieski {21,142,242}) z **białym** napisem i białym dopiskiem o cenie. PRACODAWCA zostaje jasnożółty z czarnym napisem.

## X. Ekran „Witaj” po pierwszym wejściu na pulpit (16.12.2026) – WPROWADZONE v17
- Pokazuje się raz: zaraz po formularzu (imię / imię, nazwisko, firma), przy pierwszym wejściu na pulpit.
  Po „Dalej” znika na zawsze (wraca tylko po „Resetuj”).
- Wygląd jak okno informacyjne: nagłówek drukowanymi (limonkowy), tekst wyśrodkowany, przycisk „Dalej”.
- Kierowca:
  - WITAJ, {IMIĘ}!
  - Na dobry początek sugerujemy uzupełnić w menu zakładki Auta i Dokumenty (nie jest to obowiązkowe) – razem z datami ważności
    (przegląd auta, prawo jazdy, karty). KierO przypomni Ci, zanim coś się skończy,
    a do każdej trasy wybierzesz auto i kartę jednym dotknięciem.
  - Trasy możesz też uzupełniać wstecz – nawet z całego roku – i mieć pełną rozpiskę zarobków.
  - Wszystko znajdziesz w menu pod trzema kropkami •••.
- Pracodawca:
  - WITAJ, PREZESIE FIRMY {NAZWA FIRMY}!
  - Na początek sugerujemy uzupełnić w menu zakładki Auta i Karty (nie jest to obowiązkowe) – z datami przeglądów i ważności.
    KierO będzie pilnował terminów za Ciebie.
  - Potem możesz dodać kierowców i przypisać im auta i karty – przy każdej kolejnej trasie wszystko będzie pod ręką.
  - Wszystko znajdziesz w menu pod trzema kropkami •••.
- Teksty do tłumaczenia na 13 języków.

## Y. Imię i nazwisko w nagłówku pulpitu – większe i pogrubione (16.12.2026) – WPROWADZONE v17
- Teraz: 16 pt, zwykła czcionka, WIELKIE litery, wyrównane do prawej.
- Zmiana: 20 pt, POGRUBIONE, nadal WIELKIE litery i do prawej, wyśrodkowane w pionie z logo KierO.
- Granica z lewej: taki sam odstęp od logo KierO, jak logo ma od przycisku ••• (ok. 13 pkt),
  czyli nazwisko zajmuje maks. ok. połowę szerokości ekranu.
- Długie nazwisko: czcionka zmniejsza się stopniowo do min. 12 pt; dopiero gdy i to za mało – „…” na końcu.
- Dotyczy też nazwy firmy na Pulpicie firmy i nazwiska kierowcy podglądanego przez pracodawcę (tam z miejscem na domek).

## Z. Nazwisko kierowcy w oknie dnia (pracodawca) (16.12.2026) – WPROWADZONE v17
- Pracodawca → kierowca → kalendarz → dotknięcie dnia → okno (bonus, wypłacona zaliczka, koszty, notatka).
- Nad nagłówkiem „Trasa trwa” / „Trasa zakończona” / „Dzień wolny” dodać imię i nazwisko kierowcy
  (WIELKIE, pogrubione, limonkowe), żeby było pewne, do kogo dopisujemy wpis.
- Długie nazwisko zmniejsza się do szerokości okna. Tylko w trybie pracodawcy (kierowca u siebie tego nie widzi).

## AA. „Wróć” pod każdym „Usuń” + kolejność menu pracodawcy (16.12.2026) – WPROWADZONE v17
- Zasada: na każdym ekranie, który ma na dole przycisk usuwania, pod nim (na samym dole) duży przycisk „Wróć”
  → wraca do Pulpitu (kierowca: Pulpit; pracodawca w kierowcy: Pulpit tego kierowcy).
  Chroni przed przypadkowym usunięciem „z rozpędu”.
- Sprawdzone ekrany, którym brakuje „Wróć”:
  - Historia tras (kierowca i pracodawca w kierowcy) – na dole tylko „Usuń trasę z historii”.
  - Notatki → Przegląd (kierowca i pracodawca w kierowcy) – na dole tylko „Dodaj” / „Usuń”.
  - Auta (tryb kierowcy) – na dole „Usuń auta” i „+ Dodaj auto”, „Wróć” jest tylko u pracodawcy.
- Mają już „Wróć”: Podsumowanie, Raporty, Rozliczenia firmy, Trasy, Kierowcy, Auta i Karty (pracodawca),
  podgląd zdjęcia w CMR i fotki, tryby zaznaczania do usuwania (Anuluj / Wróć).
- Menu pracodawcy (•••) gdy otwarty jest kierowca: grupa FIRMA (z „Pulpit firmy”) na samą górę,
  pod nią grupa kierowcy (Pulpit, Start/Koniec trasy, Historia tras, Podsumowanie), potem Notatki, Ustawienia.

## AB. BŁĄD: to samo auto u dwóch kierowców (pracodawca) (16.12.2026) – WPROWADZONE v17
- Sprawdzone w kodzie: przy kartach jest kontrola („KARTA PRZYPISANA DO INNEGO KIEROWCY”),
  przy autach jej nie ma – pracodawca może dać jedno auto dwóm kierowcom naraz.
- Poprawka (wzór jak przy kartach):
  - Na liście aut przy wyborze (start trasy kierowcy, zmiana auta w trasie, edycja kierowcy)
    pod zajętym autem mały pomarańczowy dopisek „Kierowca: Adam K.”.
  - Auto zajęte = inny kierowca jest nim teraz w trasie (ostatnie auto aktywnej trasy)
    albo ma je przypisane w danych kierowcy.
  - Dotknięcie zajętego auta → okno „AUTO UŻYWA INNY KIEROWCA” + rejestracja + nazwisko:
    - inny kierowca W TRASIE tym autem → tylko „Wróć” (blokada);
    - inny kierowca w domu, auto tylko przypisane → „Przenieś do tego kierowcy” / „Wróć”.
  - To samo sprawdzenie, gdy rejestrację wpisze się ręcznie i naciśnie „Dalej”.
- Tylko tryb pracodawcy (kierowca ma swoje auta tylko dla siebie).

## AC. Kolory menu pracodawcy – grupa FIRMA na czerwono (16.12.2026) – WPROWADZONE v17
- Grupa FIRMA (Pulpit firmy, Kierowcy, Trasy, Rozliczenia, Raporty, Auta, Karty):
  - przyciski w czerwieni dnia startu trasy z kalendarza ({244,77,77}) z białymi napisami;
  - pasek nagłówka „FIRMA” (wielkie litery jak teraz) w jaśniejszym, delikatniejszym odcieniu tej czerwieni, napis BIAŁY;
  - aktywna pozycja nadal niebieska (jak wszędzie).
- Grupa kierowcy (Pulpit, Start/Koniec trasy, Historia tras, Podsumowanie) i Notatki – bez zmian (ciemne).
- USTAWIENIA / Profil – bez zmian (szary).
- Razem z AA: FIRMA na samej górze menu, pod nią grupa kierowcy.

## AD. Kalendarz i notatki firmy (właściciela) (16.12.2026) – WPROWADZONE v17
- Pulpit firmy, kafelki kierowców: PIERWSZY kafelek = „FIRMA” (nazwa firmy), czerwony {244,77,77}, biały napis.
  Kafelek FIRMA jest na KAŻDEJ stronie w lewym górnym rogu – na stronę wchodzi 8 kierowców (+ FIRMA = 9 kafelków).
- Dotknięcie kafelka FIRMA → na dole kalendarz firmy (ten sam co u kierowcy: tydzień / miesiąc).
  Dotknięcie dnia → to samo okno z wszystkimi opcjami: bonus, zaliczka, koszty (3 rodzaje), notatka.
  Właściciel wpisuje, co chce – to jego prywatny kalendarz.
- Wpisy firmy NIE liczą się do wypłat kierowców ani do „Do wypłaty” na pulpicie firmy, nie trafiają do raportów kierowców.
- Menu FIRMA: nowa pozycja „Notatki” (po „Karty”) – osobne notatki firmy: lista, Dodaj, Usuń (hurtowo), Edytuj,
  kategorie kolorów jak u kierowcy. Te same notatki widać jako ikonki w kalendarzu firmy.
- Notatki kierowców zostają osobno (grupa NOTATKI pod otwartym kierowcą).

## AE. Kafelki kierowców: nazwisko + inicjał, przesuwanie palcem (16.12.2026) – WPROWADZONE v18
- Napis na kafelku: NAZWISKO + inicjał imienia, np. „Kowalski J.” (dużo Adamów → po imieniu się miesza).
- Kolejność kafelków ustawiana palcem, jak ikony w telefonie:
  - przytrzymanie kafelka (ok. 0,5 s) → kafelek „unosi się” (powiększony, z cieniem), lekkie drgnięcie;
  - przesuwanie → pozostałe kafelki rozsuwają się na bieżąco, puszczenie = nowe miejsce;
  - przeciągnięcie na lewą/prawą krawędź pola kafelków i przytrzymanie → zmiana strony (dla >8 kierowców);
  - kafelek FIRMA stoi na stałe w lewym górnym rogu, nie da się go przesunąć ani nic przed niego wstawić;
  - zwykłe dotknięcie działa jak dotąd (1. zaznacza, 2. otwiera kierowcę); przesunięcie w bok bez przytrzymania = zmiana strony.
- Kolejność zapisana w danych firmy (przetrwa restart, jest w kopii zapasowej).
- Nowy kierowca trafia na koniec. Na start (bez ręcznej kolejności) – alfabetycznie po nazwisku.
- Ta sama kolejność obowiązuje na liście „Kierowcy” w menu (ustalone).

## AF. Kolejność list i menu w kierowcy (16.12.2026) – WPROWADZONE v19
- Trasy i Rozliczenia firmy: przy tym samym dniu startu wyżej ten kierowca, który jest wyżej na kafelkach.
- Auta (kierowca i pracodawca): alfabetycznie po rejestracji; auto bieżącej trasy zostaje na górze.
- Karty: alfabetycznie (było). Notatki: wg daty (było).
- Menu pracodawcy w otwartym kierowcy: na górze menu kierowcy (nazwisko), potem Notatki,
  niżej FIRMA zwinięta – dotknięcie nagłówka FIRMA rozwija/zwija jej pozycje. Na Pulpicie firmy FIRMA rozwinięta na górze.

## AG. Raporty (firma) – nachodzące kwoty w polu RAZEM (16.12.2026) – WPROWADZONE v20
- Teraz ostatnia linijka: „Wypłacone zaliczki” po lewej i „Zwroty · Potrącenia” po prawej w jednej linii → nachodzą na siebie.
- Poprawka: pole RAZEM o jedną linijkę wyższe, kwoty w dwóch równych kolumnach (lewa / prawa połowa):
  - Dniówki            |
  - Wypłacone zaliczki | Bonusy
  - Zwroty             | Potrącenia
  Każda pozycja mieści się w swojej połowie (dłuższe języki – mniejsza czcionka), kwoty pełne (nie skrócone).

## AH. BŁĄD: trasa kierowcy widoczna w kalendarzach przeglądu i ważności (16.12.2026) – WPROWADZONE v20
- Przyczyna (sprawdzone w kodzie): każdy miesięczny kalendarz wyboru daty koloruje dni aktywnej trasy
  aktualnie wczytanego kierowcy. Na Pulpicie firmy wczytany jest zaznaczony kafelek → jego trasa
  pojawia się np. w „Przegląd do” nowego auta, w „Ważna do” karty/dokumentu.
- Poprawka: kalendarze „czyste” – bez kolorów tras i bez znaczków – w:
  przeglądzie auta (Przegląd do), ważności kart i dokumentów (Ważna/Ważny do), „Od kiedy tym autem?”,
  „Kiedy wypłacono?”, wyborze daty notatki, Od/Do w raportach.
  Widoczny zostaje tylko dzisiejszy dzień (niebieski) i wybrany dzień.
- Trasy zostają tam, gdzie mają sens: Start trasy, Koniec trasy, kalendarz na Pulpicie, dodawanie bonusu/zaliczki.

## AI. Zmiana auta u pracodawcy: zamiana, „Brak auta”, błąd przypisania, info o karcie (16.12.2026) – WPROWADZONE v20
- BŁĄD (sprawdzone w kodzie): kierowca w domu → AUTO „Zmień” → wybór wolnego auta zapisywał się do
  ogólnego „ostatnio wybranego auta”, a nie do kierowcy – dlatego wracało stare auto.
  Poprawka: wybrane auto zapisuje się u tego kierowcy (i zdejmuje się z innego kierowcy w domu, jeśli tam było).
  Dotyczy też nowego kierowcy bez auta (AUTO „Wybierz auto” → dotknięcie auta nic nie robi – potwierdzone przez użytkownika)
  oraz auta dodanego przyciskiem „+ Dodaj auto” w tym oknie.
- Nowa pozycja na górze listy aut (Zmień auto): „Brak auta”.
  - kierowca w domu → zdejmuje przypisane auto;
  - kierowca w trasie → od wybranego dnia jedzie bez auta (auto się zwalnia dla innych).
- Wybór auta, którym INNY kierowca jest w trasie:
  - obaj w trasie i ten kierowca ma auto → pytanie „Zamienić kierowców autami?” + kalendarz „Od kiedy?”
    → obu trasom od tego dnia wpisuje się zamienione auto (każdy raport auta liczy swoje odcinki);
  - w pozostałych przypadkach blokada z tekstem:
    „Najpierw zakończ jego trasę, zmień mu auto lub ustaw auto na „Brak auta”.”
- Auto tylko przypisane innemu kierowcy (w domu) → jak dotąd „Przenieś do tego kierowcy”,
  a po przeniesieniu krótka informacja: „Jan Kowalski zostaje bez auta.”
- Karty: po „Przenieś do tego kierowcy” informacja: „Jan Kowalski zostaje bez przypisanej karty.”
  (gdy nie ma już żadnej innej karty); u niego w polu KARTY widać „Bez karty”.

## AJ. Dokumenty kierowcy – jeden przycisk (16.12.2026) – WPROWADZONE v20
- Zamiast „+ Wiza / + Karta / + Inne” jeden „+ Dodaj dokument” (nazwa → data ważności), pod nim „Wróć” do Pulpitu.

## AK. Okna ostrzeżeń przy starcie aplikacji (16.12.2026) – WPROWADZONE (v21)
- Dotyczy okien z łańcucha startowego: przegląd auta, ważność dokumentów (kierowca), ważność kart (pracodawca).
- Przy starcie aplikacji nie ma dokąd „wrócić”, więc dolny przycisk „Wróć” zmienia się na „Ignoruj” (działa jak dotychczasowe Ignoruj: ostrzeżenie zostaje, pokaże się następnym razem).
- Środkowy „Ignoruj” razem z dopiskiem „Ostrzeżenie zostaje.” znika.
- Zostają: Edytuj datę (u góry), Usuń ostrzeżenie (środek, z dopiskiem), Ignoruj (na dole).
- Propozycja: to samo okno otwarte z listy Ostrzeżenia ma na dole „Wróć” (powrót do listy), też bez środkowego Ignoruj.

## AL. Auta kierowcy – kolor napisu o przeglądzie (16.12.2026) – WPROWADZONE (v21)
- Profil kierowcy → Auta: auto z kończącym się przeglądem ma czerwoną ramkę (bez zmian).
- Napis „Przegląd kończy się za X dni” ma być czerwony, w tym samym kolorze co ramka.
- Rejestracja i pozostałe informacje zostają w dotychczasowych kolorach.

## AM. Szczegółowo – auta w trasie (16.12.2026) – WPROWADZONE (v21)
- Okno „Szczegółowo” (rozliczenie trasy, u kierowcy i u pracodawcy) pokazuje też zmiany auta.
- W nagłówku szczegółów trasy (daty, liczba dni, stawka dzienna) usuwamy rejestrację.
- Zaraz pod nagłówkiem, przed wpisami (bonusy, zaliczki itd.), lista aut w tym samym kolorze co nagłówek, np.:
  - PCT 99130: 01.12 – 14.12
  - WGM 12345: 14.12 – 16.12 (dziś, jeśli trasa trwa; dla zakończonej trasy – do jej końca)
- Dzień zmiany auta występuje w obu wierszach (jak w kalendarzu).
- Trasa z jednym autem: jeden wiersz z całym zakresem dat.

## AN. Pulpit kierowcy – kafel „Zarobione”, ujemne „Do wypłaty” (16.12.2026) – WPROWADZONE (v21)
- Na kafelku „Zarobione” na pulpicie: napis „Do wypłaty” zostaje żółty.
- Kwota do wypłaty: gdy jest ujemna (np. zaliczka wzięta na początku trasy), wyświetla się na czerwono.
- Gdy jest dodatnia (lub zero), kwota ma ten sam kolor co napis „Do wypłaty” (bez zmian).
- Okno po kliknięciu kafelka – bez zmian.

## AO. „Dodaj starszą trasę” w czasie trwającej trasy (16.12.2026) – WPROWADZONE (v21)
- Problem: gdy trasa trwa, przycisk startu trasy znika i nie da się dopisać starej trasy.
- W menu (••• ) pod pozycją „Koniec trasy” dochodzi „Dodaj starszą trasę”:
  - w profilu kierowcy (gdy trasa trwa),
  - w profilu pracodawcy w otwartym kierowcy (pulpit kierowcy, gdy ten kierowca jest w trasie).
- Działa jak dodanie trasy z przeszłości: wybór auta, daty startu i końca, stawka, zapis jako zakończona trasa.
- Stara trasa nie może kolidować z aktualną ani z innymi trasami:
  - musi się skończyć przed dniem startu aktualnej trasy,
  - nie może nachodzić na żadną zapisaną trasę (blokada jak przy dwóch trasach tego samego dnia).
- Aktualna trasa zostaje nietknięta (nadal aktywna).

## AP. Raporty firmy – „Zostało do wypłaty” po oznaczeniu Wypłacono (16.12.2026) – WPROWADZONE (v21)
- Stan obecny: oznaczanie istnieje (rozliczenie trasy → „Wypłacono” z datą, widać na niebiesko w Rozliczeniach),
  ale Raporty pokazują „Do wypłaty” = suma wszystkich tras (wypłacone + niewypłacone), więc wypłata nie zmniejsza kwoty.
- Zmiana w karcie RAZEM:
  - u góry, duża: „Suma zarobiona” (całość zarobiona przez zaznaczonych kierowców w okresie),
  - pod nią: „Zostało do wypłaty” = tylko nierozliczone (bez tras oznaczonych Wypłacono),
  - dodatkowo krótko: „Wypłacono: X” (to, co już oznaczone), żeby suma się zgadzała.
- W wierszu kierowcy na liście: „Do wypłaty” → „Zostało do wypłaty” (tylko niewypłacone).
- Po oznaczeniu trasy jako Wypłacono kwota „Zostało do wypłaty” w Raportach od razu maleje.
- CSV/PDF raportu: kolumna „Do wypłaty” → „Zostało do wypłaty” + kolumna „Wypłacono”.

## AQ. Firma → Rozliczenia → szczegóły rozliczenia (16.12.2026) – WPROWADZONE (v22)
- Po kliknięciu rozliczenia z listy (menu FIRMA → Rozliczenia) otwiera się ekran „Rozliczenie”.
- Na samej górze tego ekranu, przed rejestracją / startem / dniami w trasie: imię i nazwisko kierowcy, którego rozliczenie jest pokazane (np. „Adam Kowalski”).
- Na samym dole dochodzi duży przycisk „Wróć” (powrót do listy Rozliczeń).
- Przycisk w prawym górnym narożniku znika (zastępuje go „Wróć” na dole).

## AR. Raport jednego kierowcy (Podsumowanie miesiąc / kwartał / rok) – wypłacone i zostało (16.12.2026) – WPROWADZONE (v22)
- Droga: FIRMA → Raporty → klik w kierowcę → Podsumowanie (miesięczne / kwartalne / roczne).
- Problem: duży niebieski box „Łącznie do wypłaty” pokazuje całą kwotę, bez informacji, ile już wypłacono (np. Adam Nowak: 4680 zł, choć w Raportach „Zostało do wypłaty: 0”).
- Zmiana na dole podsumowania – trzy linie zamiast jednej:
  - „Wypłata łączna: X” (zamiast „Łącznie do wypłaty”),
  - „Wypłacono: Y” (trasy oznaczone Wypłacono),
  - „Zostało do wypłaty: Z”.
- Kwoty zgodne z Raportami (to samo liczenie co AP). Dotyczy też Podsumowania u kierowcy.

## AS. Notatki firmy – przypomnienie przy następnym uruchomieniu (16.12.2026) – WPROWADZONE (v22)
- Profil firmy → Notatki (kalendarz firmy): po wpisaniu notatki i „Zapisz” pytanie:
  „Przypomnieć tę notatkę przy następnym uruchomieniu?” – Tak / Nie (jak pytanie o listę „Przed wyjazdem” u kierowcy).
- Tak → notatka trafia na listę przypomnień firmy.
- Przy uruchomieniu aplikacji (tryb pracodawcy, po oknach ważności kart/aut) wyskakuje okno z przypomnieniami:
  - lista notatek (początek tekstu…), jak u kierowcy,
  - dotknięcie notatki otwiera jej pełny tekst z dwoma przyciskami:
    - „Usuń przypomnienie” (u góry) – więcej się nie wyświetli (sama notatka zostaje w Notatkach),
    - „Ignoruj” (na dole) – pokaże się znowu przy następnym uruchomieniu.
  - jedna notatka → od razu pełny tekst z tymi dwoma przyciskami.
- Lista znika, gdy wszystkie przypomnienia są usunięte lub zignorowane w tym uruchomieniu.

## AT. Profil – „Wróć” na dole zamiast domku (16.12.2026) – WPROWADZONE (v22)
- Ekran Profil (ustawienia: język, nazwa firmy / imię i nazwisko itd.), w trybie kierowcy i pracodawcy.
- Usuwamy ikonę domku w prawym górnym rogu.
- Na samym dole duży przycisk „Wróć” (powrót do pulpitu), jak na pozostałych ekranach.
- Zasada na przyszłość: wszędzie „Wróć” na dole zamiast domku u góry (sprawdzić pozostałe ekrany z domkiem).
- Licznik wersji próbnej pracodawcy (7 dni) w Profilu – część sekcji T (licencje), robimy na końcu razem ze zmianami w konsoli Google Play.

## AU. Rozliczenie trasy po oznaczeniu Wypłacono – trzy linie jak w Podsumowaniu (16.12.2026) – WPROWADZONE (v23)
- Dotyczy każdego rozliczenia (paragonu) trasy: Historia tras kierowcy (u pracodawcy i u kierowcy), FIRMA → Rozliczenia, Trasy, Auta → trasa.
- Dziś: trasa oznaczona „Wypłacono 16.12.2026” nadal pokazuje w niebieskim polu „SUMA DO WYPŁATY: X”, jakby nic nie było wypłacone.
- Zmiana: gdy trasa jest oznaczona Wypłacono (całość) albo Częściowo rozliczona, niebieskie pole ma ten sam układ co Podsumowanie (AR):
  - „Wypłata łączna: X”,
  - „Wypłacono: Y” (+ data wypłaty, jeśli jest),
  - „Zostało do wypłaty: Z” (po pełnej wypłacie 0,00 zł).
- Częściowe rozliczenie („Otrzymano X z Y / Pozostało”) przechodzi na ten sam układ trzech linii.
- Trasa niewypłacona – bez zmian („SUMA DO WYPŁATY” duża kwota).
- To samo w eksporcie PDF rozliczenia.
- Dopisek (16.12.2026): „Zostało do wypłaty” (zarobione − wypłacone, całość lub częściowo) ma być podstawową,
  czytelną informacją na każdym polu z rozliczeniem – także na kartach list (Historia tras, FIRMA → Rozliczenia):
  wypłacone w całości → „Zostało do wypłaty: 0,00 zł” + „Wypłacono 16.12.2026”.

## AV. Menu FIRMA zwinięte – „Pulpit firmy” zawsze widoczny; nazwisko w Historii tras (16.12.2026) – WPROWADZONE (v24)
1. Pracodawca w otwartym kierowcy: grupa FIRMA na dole jest zwinięta, przez co „Pulpit firmy” znika z menu.
   Zmiana: przy zwiniętej FIRMIE pozycja „Pulpit firmy” zostaje widoczna (jedyna); reszta (Kierowcy, Trasy, Rozliczenia…) rozwija się po dotknięciu nagłówka FIRMA.
2. Pracodawca → kierowca → Historia tras: na górze, nad listą tras, czarny pasek z imieniem i nazwiskiem oglądanego kierowcy
   (jak w nagłówkach innych ekranów), żeby było wiadomo, czyją historię się przegląda.
   Podsumowanie – bez zmian (nazwisko już jest w spisie).

## AW. Kalendarz miesięczny zawsze po uruchomieniu (16.12.2026) – WPROWADZONE (v24)
- Po uruchomieniu aplikacji (po oknach ostrzeżeń / przypomnień) pierwszy ekran – pulpit kierowcy i pulpit firmy –
  zawsze pokazuje kalendarz miesięczny.
- Nawet jeśli przed zamknięciem aplikacji był ustawiony widok tygodniowy, przy następnym starcie wraca miesięczny.
- W trakcie pracy przełączanie na tygodniowy działa jak dziś (pracodawca: wybór zostaje przy przechodzeniu między kierowcami do końca uruchomienia).

## AX. Profil – usunąć „Ekran powitalny”, dodać stopkę / „O aplikacji” (16.12.2026) – WPROWADZONE (v24): e-mail tom.ortyl@icloud.com, napisy WIELKIMI i wyśrodkowane, KREATYWNY TOMEK GAMES na niebieskim z białym pogrubionym; link do polityki prywatności – dodać, gdy będzie strona
- Usuwamy przycisk „Ekran powitalny” z Profilu (kierowca i pracodawca) – dubluje „Tryb” i Profil, miał błąd z trybem, omijałby licencje.
- Na jego miejscu przycisk „O aplikacji” (szary, jak pozostałe) → okno:
  - logo KierO, „Wersja 1.0 (23)”,
  - „Aplikacja stworzona przez kierowcę dla kierowców.”,
  - „© 2026 Kreatywny Tomek Games”,
  - „Kontakt i zgłaszanie błędów: …” (adres do ustalenia – osobny, publiczny e-mail),
  - „Polityka prywatności” (link do strony – wymagany przez Google Play),
  - „Twoje dane są zapisane tylko w tym telefonie.”,
  - przycisk „Wróć”.
- Dodatkowo cienka stopka na dole Profilu, nad „Wróć”, małym szarym drukiem:
  „KierO 1.0 (23) · © 2026 Kreatywny Tomek Games”.
- Numer wersji brany automatycznie z buildu (version_name + version_code).

## AY. Profil – stopka koliduje z przyciskiem „Pełna wersja”; polityka prywatności (16.12.2026) – WPROWADZONE (v26)
- W wersji próbnej pod przyciskami Profilu jest przycisk „Pełna wersja · próba X dni”; nowa stopka „KierO 1.0 (24) · © 2026 …” nachodzi na niego (nie mieści się).
- Zmiana: usuwamy stopkę z dołu Profilu – wersja i © zostają tylko w oknie „O aplikacji”. Przycisk „Pełna wersja” zostaje.
- Polityka prywatności:
  - w oknie „O aplikacji” przycisk/link „Polityka prywatności” (otwiera stronę w przeglądarce),
  - ten sam adres w Google Play Console (wymagany),
  - treść: dane tylko w telefonie, aplikacja nic nie wysyła, zdjęcia/PDF wysyła tylko użytkownik przez wybraną aplikację, zakupy obsługuje Google Play, kontakt tom.ortyl@icloud.com,
  - strona: JUŻ ISTNIEJE (od v9, PL + EN): https://giloo33.github.io/Tommytv/kiero-privacy.html (GitHub Pages, plik docs/kiero-privacy.html na gałęzi domyślnej claude/funny-dijkstra-121nwp).
  - ZROBIONE 16.12.2026: polityka uzupełniona (tryb pracodawcy, kopia zapasowa, pełna wersja kierowca/pracodawca), opublikowana na gałęzi domyślnej.
  - Zostaje do „wprowadź”: przycisk „Polityka prywatności” w oknie „O aplikacji” + usunięcie stopki z Profilu.

## AZ. Pracodawca w kierowcy – „NIE ZARABIA” i szybki powrót do pulpitu firmy (16.12.2026) – WPROWADZONE (v25): czerwony przycisk FIRMA obok ••• (zamiast logo); poprawka AW: kierowca bez trasy też z kalendarzem miesięcznym
1. Kafel ZAROBIONE u pracodawcy (kierowca bez trasy): „NIE ZARABIASZ” → „NIE ZARABIA” (chodzi o pracownika). U kierowcy bez zmian.
2. Szybki powrót do pulpitu firmy z pulpitu kierowcy (bez szukania w menu •••):
   - propozycja: w nagłówku, w miejscu logo KIERO, czerwony przycisk „‹ FIRMA” (wysokość jak •••, kolor czerwieni FIRMY, biały napis);
     dotknięcie → Pulpit firmy. Imię i nazwisko kierowcy zostaje po prawej.
   - tylko w trybie pracodawcy, na pulpicie otwartego kierowcy.
- Symulacja (16.12): kierowca z 4 zaliczkami, 2 kosztami, 2 bonusami jednego dnia – pasek dnia na dole („Środa · 16.12 · Dzień trasy”)
  nie wychodzi poza ekran: wpisy są zgrupowane po rodzaju (Bonus · 50 zł + 25 zł; Zaliczka · 200 + 150 + 100 + 50 zł),
  widać 2 wiersze, trzeci (koszty) po przewinięciu palcem w pasku (suwak po prawej). Pełna lista – po dotknięciu dnia.

## BA. Przypomnienie o przeglądzie auta – 30 dni (17.12.2026) – WPROWADZONE v28
- Przegląd auta: ostrzeżenie (ramka, napis, okno przy uruchomieniu) i wpis w kalendarzu 30 dni przed terminem zamiast 10.
- Tak samo w trybie kierowcy i pracodawcy. Dokumenty i karty zostają na 30 dniach (już są).

## BB. Okno ostrzeżenia przy wyborze auta / karty / dokumentu (17.12.2026) – WPROWADZONE v28
- Dziś: na liście wyboru tylko czerwona obwódka + napis; po wyborze okno tylko gdy przegląd już minął („UWAGA! BRAK PRZEGLĄDU!”).
- Nowe: po wyborze auta, karty lub dokumentu, któremu kończy się termin (30 dni, BA) – okno:
  - auto: „UWAGA! KONIECZNY PRZEGLĄD ZA X DNI” + „Przegląd do dd.mm.rrrr”,
  - karta / dokument: „UWAGA! KOŃCZY SIĘ TERMIN WAŻNOŚCI” + pod spodem nazwa (np. karta DKV) + „Ważna do dd.mm.rrrr”.
  - przyciski: Edytuj datę (to samo okno edycji z „Dodaj przypomnienie do kalendarza”) / Dalej.
- Minione terminy (rozróżnione):
  - auto: „UWAGA! BRAK PRZEGLĄDU!” + rejestracja (jak dziś),
  - karta / dokument: „UWAGA! KONIEC DATY WAŻNOŚCI” + pod spodem nazwa dokumentu/karty + „Była ważna do dd.mm.rrrr”.
- Tryb kierowcy i pracodawcy.

## BC. Dodawanie auta – po ustawieniu daty przeglądu „Zapisz” zamiast „Wróć” (17.12.2026) – WPROWADZONE v28
- Dziś: Auta → Dodaj auto → rejestracja → Gotowe → data przeglądu → OK → ekran auta (edycja, Usuń, na dole „Wróć”) – wygląda, jakby auto nie było zapisane.
- Nowe: na tym ekranie po dodaniu nowego auta dolny przycisk „Zapisz” → wraca do listy aut. Kierowca i pracodawca.

## BD. Ostrzeżenie i ALARM – wygląd i zasady (17.12.2026) – WPROWADZONE v28
- Dotyczy aut, kart i dokumentów; kierowca i pracodawca.
- Ostrzeżenie (≤30 dni do terminu, BA): okno ze stałą czerwoną ramką, ikona ⚠ przy napisie
  („⚠ UWAGA! KONIECZNY PRZEGLĄD ZA X DNI” / „⚠ UWAGA! KOŃCZY SIĘ TERMIN WAŻNOŚCI” + nazwa).
  Pokazuje się samo przy każdym uruchomieniu aplikacji i przy wyborze (BB).
- ALARM (po terminie): pulsująca czerwona ramka (grubieje/jaśnieje ~1 raz na sekundę), u góry czerwony pasek
  „⚠ ALARM” z białym napisem, tekst „UWAGA! BRAK PRZEGLĄDU!” + rejestracja / „UWAGA! KONIEC DATY WAŻNOŚCI” + nazwa,
  pod spodem: „Jazda bez ważnego przeglądu grozi mandatem.” / „Jazda z nieważnym dokumentem grozi mandatem.”
  Pulsująca ramka także na listach (Auta, Karty, Dokumenty) i na Pulpicie przy rejestracji – aż do zmiany daty.
- Przyciski (oba okna): Edytuj datę (okno z „Dodaj przypomnienie do kalendarza”) · Ignoruj (dalej; wróci przy
  następnym uruchomieniu) · Usuń ostrzeżenie (okno nie wraca do zmiany daty; ramka na liście zostaje).
- Do potwierdzenia: krótka wibracja telefonu przy pokazaniu ALARMU.
- BD – układ okna (USTALONE): wszystko WIELKIMI literami i wyśrodkowane, wibracja przy ALARMIE – TAK.
  - Auto, przed terminem:   UWAGA! / duży ⚠ / KONIECZNY PRZEGLĄD / rejestracja / ZA / bardzo duże „20 DNI” / przyciski.
  - Dokument, przed terminem: UWAGA! / duży ⚠ / KOŃCZY SIĘ / TERMIN WAŻNOŚCI / nazwa dokumentu / ZA / duże „20 DNI” / przyciski.
  - Po terminie (ALARM): pasek „⚠ ALARM”, pulsująca ramka; UWAGA! / duży ⚠ / BRAK PRZEGLĄDU (auto) albo
    KONIEC DATY WAŻNOŚCI (dokument) / rejestracja lub nazwa / „PO TERMINIE OD X DNI” (duże) / „BYŁ WAŻNY DO dd.mm.rrrr” /
    zdanie o mandacie / przyciski.
- v28: bez zdania o mandacie (USTALONE); małym drukiem „Przegląd do / Ważny do dd.mm.rrrr”; wibracja przy ALARMIE;
  pracodawca przy uruchomieniu dostaje też ostrzeżenia o autach (wcześniej tylko karty).

## BE. Wybór roku w kalendarzu ważności (zgłoszenie testera, 17.12.2026) – czeka na „wprowadź”
- Problem: przy dacie ważności dokumentów (prawo jazdy, paszport, dowód osobisty, karta kierowcy itd.) terminy bywają bardzo odległe (np. 2041), a kalendarz zmienia tylko miesiąc – trzeba długo klikać „›”.
- Do zrobienia: szybki wybór roku w kalendarzu dat ważności (dokumenty, karty, przegląd auta – kierowca i pracodawca), np. dotknięcie nazwy „Miesiąc Rok” otwiera siatkę lat do wyboru, albo dodatkowe przyciski « » (± rok).

## BF. Poprawka: aplikacja nie startowała u testera (17.12.2026) – WPROWADZONE v29
- Błąd: „splash.lua:21: Cannot create image: rgba16 images are not supported on this system” – logo ekranu startowego
  (splash_logo.png) i ikonki (biala, bonus, inne, notatki, zaliczka) były zapisane jako PNG 16-bit.
- Naprawa: wszystkie PNG przekonwertowane na 8-bit; ładowanie logo w splash/licencji w pcall (bez mipmap gdy trzeba, a w razie
  błędu bez logo); obrazki z plików 16-bit w codea_modern są w razie potrzeby kopiowane do rgba8.

## BG. Pauzy tygodniowe w kalendarzu (prośba testerów, 18.12.2026) – czeka na „wprowadź”
- NIE robimy tachografu (od tego są inne aplikacje) – tylko pauzy tygodniowe 24 h / 45 h i rozliczanie „do oddania”.
- Przepisy (rozp. WE 561/2006 art. 8, zm. 2020/1054) – do ostatecznego sprawdzenia przed wdrożeniem:
  - regularna pauza tygodniowa ≥ 45 h; skrócona ≥ 24 h (krótsza niż 24 h nie jest pauzą tygodniową);
  - tydzień = pn 00:00 – nd 24:00; w 2 kolejnych tygodniach: 2 regularne albo 1 regularna + 1 skrócona;
  - skrócenie (45 h − faktyczna) trzeba oddać w całości (en bloc) przed końcem 3. tygodnia po tygodniu skróconej pauzy,
    dołączone do innego odpoczynku ≥ 9 h;
  - pauza tygodniowa musi się zacząć najpóźniej po 6 okresach 24 h od końca poprzedniej;
  - transport międzynarodowy: można 2 skrócone z rzędu (za granicą), jeśli w 4 kolejnych tygodniach są 4 pauzy, w tym
    min. 2 regularne, a oddanie następuje przed kolejną regularną pauzą;
  - regularnej pauzy i pauzy ≥ 45 h z oddaniem nie wolno spędzać w kabinie (tylko informacja).
- Propozycja działania:
  - w kalendarzu (dotknięcie dnia) „Rozpocznij pauzę” / „Zakończ pauzę” z datą i GODZINĄ (też wpis wsteczny);
  - aplikacja liczy długość: ≥ 45 h = regularna, 24–45 h = skrócona (np. 27 h → do oddania 18 h), < 24 h = ostrzeżenie;
  - „Do oddania: 18 h – do nd 11.01, 24:00” na pulpicie/w szczegółach; nadwyżka ponad 45 h w kolejnych pauzach
    (albo osobny wpis „Oddanie pauzy”) automatycznie zmniejsza dług; po terminie – ostrzeżenie (ramka jak przy dokumentach);
  - przypomnienie „Pauzę tygodniową musisz zacząć do dd.mm gg:mm” (6×24 h od końca ostatniej);
  - sprawdzanie zasady 2 tygodni (i wariantu międzynarodowego 4 tygodni) – ostrzeżenie, gdy coś się nie zgadza;
  - oznaczenie w kalendarzu: pasek/kolor dni pauzy (inny niż trasa), ikonka przy dniu startu i końca pauzy;
  - lista „Pauzy” (historia) z typem, długością i stanem oddania; dostępne też dla pracodawcy przy kierowcy (podgląd);
  - drobny dopisek: „Orientacyjnie – obowiązują wskazania tachografu i przepisy”.

### BG – UPROSZCZENIE (ustalone 18.12.2026) – zastępuje „Propozycję działania” powyżej
- Tylko informacyjnie, bez rozliczania wszystkich odpoczynków (dziennych nie wpisujemy, czasu jazdy nie liczymy).
- Osobny ekran w menu: „Tachograf – pomocnik” z własnym kalendarzykiem (główny kalendarz tras zostaje czysty).
- Kierowca zaznacza tylko pauzy tygodniowe: start (data + godzina) i koniec (data + godzina); też przycisk „Pauza teraz”.
- Aplikacja pokazuje: długość, rodzaj (regularna / skrócona / za krótka), „Do oddania X h jednym ciągiem do nd dd.mm 24:00”,
  „Następną pauzę zacznij najpóźniej dd.mm gg:mm” (6×24 h) i czy następna musi być regularna (zasada 2 tygodni).
- Oddanie: kierowca sam dotyka „Oddałem ✓” przy pauzie (z datą). Podpowiedź: jeśli kolejna wpisana pauza ma nadwyżkę ponad 45 h
  ≥ dług – aplikacja zaproponuje „Zaliczyć jako oddanie?” (Tak/Nie).
- Ostrzeżenia: ~7 dni przed terminem oddania i po terminie (ramka jak przy dokumentach); dzień przed terminem rozpoczęcia pauzy.
- Przykład testowy: pauza pt 18.12 09:00 – sob 19.12 11:00 = 26 h skrócona → do oddania 19 h do nd 10.01.2027 24:00;
  następna pauza najpóźniej pt 25.12 11:00 i musi być regularna (≥ 45 h); oddanie np. pauza 64 h (45 + 19).
- Pomysły do tego ekranu (bez liczenia czasu jazdy, bez Bluetooth z tachografem):
  - przypomnienie o zgraniu karty kierowcy (co 28 dni) z datą ostatniego zgrania;
  - w Autach: data legalizacji/kalibracji tachografu (co 2 lata) z ostrzeżeniem 30 dni jak przegląd;
  - ściągawka zasad: pauza dzienna 11 h (skrócona 9 h, dzielona 3 + 9), przerwa 45 min po 4,5 h jazdy, pauza tygodniowa 45/24 h.

## BH. Zwijane menu kierowcy (18.12.2026) – WPROWADZONE (Codea, do testów na iPadzie)
- Sekcje: TRASA I ROZLICZENIA, TACHOGRAF, NOTATKI, AUTA I DOKUMENTY, CMR I ZDJĘCIA (akordeon – otwarta jedna, na start ta
  z bieżącym ekranem); USTAWIENIA/Profil zawsze widoczne. Czerwona kropka przy TACHOGRAF, gdy termin oddania ≤ 7 dni / minął
  albo do rozpoczęcia pauzy zostało ≤ 24 h.
- BE wprowadzone: w kalendarzach dat ważności (i innych „czystych”) dotknięcie „Miesiąc Rok” otwiera siatkę 24 lat.
- BG wprowadzone (wersja uproszczona): ekran „Pauzy tygodniowe” – Pauza teraz / Dodaj pauzę (data + godzina, 5 min),
  Zakończ teraz / Inna godzina, karta „Do oddania X h jednym ciągiem do … · za pauzę z …”, historia, okno pauzy
  (Oddałem ✓ / Cofnij, Zmień początek/koniec, Usuń), pytanie o zaliczenie nadwyżki ponad 45 h jako oddania.
- Jeszcze nie: powiadomienia przy uruchomieniu o pauzach, zgranie karty co 28 dni, legalizacja tachografu w Autach, ściągawka.
- Zgodność z Codea (Lua 5.4): string.format z %d dla liczb niecałkowitych (nakładka na początku Main.lua).

## BI. Kalendarz pauz w menu TACHOGRAF (18.12.2026) – WPROWADZONE (dni pauzy jasnoczerwone)
- TACHOGRAF ma 2 pozycje: „Pauzy tygodniowe” (obecny ekran) i „Kalendarz pauz”.
- Kalendarz pauz wygląda jak kalendarz na Pulpicie (miesiąc), ale zamiast tras pokazuje pauzy:
  - dni objęte pauzą – czerwone kafelki (bez tras);
  - dzień startu pauzy – kółeczko, dzień końca – kreska (te same znaczniki co przy starej trasie), w kolorze ciemnoniebieskim.
- Dotknięcie dnia w kalendarzu pauz → „Start pauzy” / „Koniec pauzy” (z wyborem godziny) – zapis do pauz tygodniowych.
- Na głównym Pulpicie w oknie dnia też „Start pauzy” / „Koniec pauzy” – zapis trafia tylko do kalendarza pauz,
  na głównym kalendarzu pauz nie widać.

## BJ. Ostrzeżenia o oddaniu pauzy (18.12.2026) – czeka na „wprowadź”
- Teraz (stan obecny): oznaczanie „Oddałem ✓” w oknie pauzy (z historii) + automatyczne pytanie przy długiej pauzie;
  ostrzeżenie tylko na ekranie Pauzy (czerwona ramka ≤ 7 dni / po terminie) i czerwona kropka przy TACHOGRAF w menu.
- Do zrobienia: okno przy uruchomieniu aplikacji (ten sam wygląd co ostrzeżenia dokumentów/przeglądu):
  UWAGA! / ⚠ / ODDAJ PAUZĘ / „19 h” (duże) / „jednym ciągiem do Nd 03.01, 24:00” / małym drukiem „za skróconą pauzę z 11.12”;
  od 7 dni przed terminem żółte/czerwone, po terminie ALARM (pulsująca ramka, wibracja).
  Przyciski: „Oddałem ✓” (zaznacza oddanie), „Ignoruj” (pokaże się przy następnym uruchomieniu).
- Drugie okno: „Pauzę tygodniową zacznij najpóźniej Cz 24.12, 11:43” – gdy zostało ≤ 24 h (i nie trwa pauza).

## BK. „Zacznij oddawać najpóźniej” zamiast samego terminu końca (18.12.2026) – czeka na „wprowadź”
- Termin końca pokazujemy jako Nd …, 23:59 (minuta zapasu) zamiast 24:00.
- Główna informacja na karcie: „Zacznij oddawać najpóźniej: So 26.12, 07:49” = 23:59 w dniu terminu − godziny do oddania.
- Gdy kilka pauz ma termin w tym samym (lub wcześniejszym) dniu, liczymy razem (np. 20 h 50 min + 19 h 20 min = 40 h 10 min),
  bo każde oddanie jest osobnym ciągiem i oba muszą się zmieścić przed terminem.
- Mały dopisek: oddanie dokleja się do odpoczynku ≥ 9 h (np. dobowego albo tygodniowego).
- To samo w oknie ostrzeżenia z BJ.

## BL. Poprawki iPad (18.12.2026) – WPROWADZONE
- Błąd Codea przy „Nazwa firmy” (Main.lua: keyboard.atTop – pole tylko w LÖVE): ustawiane przez pcall.
- Menu kierowcy: „Pulpit” zawsze widoczny, także gdy sekcja TRASA I ROZLICZENIA jest zwinięta.
- Zakupy Google Play działają tylko w wersji Android (LOVE_LICENSE); w Codea ich nie ma – pod Apple podepniemy później.

## BM. Dwie skrócone pauzy pod rząd + pauzy za blisko siebie (18.12.2026) – czeka na „wprowadź”
Reguła (561/2006 art. 8, po Pakiecie Mobilności – orientacyjnie, do potwierdzenia z ITD/BAG):
- Normalnie w 2 kolejnych tygodniach: 2 regularne albo 1 regularna + 1 skrócona → 2 skrócone pod rząd NIEDOZWOLONE.
- Wyjątek – transport międzynarodowy, pauzy poza krajem siedziby firmy: wolno 2 skrócone pod rząd,
  jeśli w 4 kolejnych tygodniach są ≥ 4 pauzy tygodniowe, w tym ≥ 2 regularne.
  Oddanie obu skróconych – PRZED następną regularną pauzą (doklejone do niej), a nie do końca 3. tygodnia.
Co ma robić KierO:
- Wykryć 2 skrócone pod rząd (bez regularnej pomiędzy):
  - pomarańczowa informacja „Dwie skrócone pauzy pod rząd – dozwolone tylko w transporcie międzynarodowym”;
  - na karcie „Następna pauza”: „musi być regularna + oddanie: 45 h + 40 h 10 min = 85 h 10 min”;
  - termin obu oddań = najpóźniejszy start następnej pauzy (6 × 24 h po końcu ostatniej), jeśli jest wcześniejszy niż koniec 3. tygodnia.
- Ostrzec, gdy nowa pauza tygodniowa zaczyna się mniej niż ok. 6 dni po poprzedniej
  (np. dwie pauzy w jednym tygodniu, 30 h odstępu) – „Pauzy za blisko siebie – sprawdź daty”.

## BN. Zabezpieczenie przed kopiowaniem (18.12.2026) – NIE ROBIĆ TERAZ, do zrobienia przed premierą
Zgłoszenie testera: aplikację wyodrębnioną z telefonu przeniósł przez OTG na inny telefon i działa z innym mailem.
- Zakupy (9,99 / 19,99) już weryfikuje Google Play na każdym telefonie – kopia nie dostanie pełnej wersji za darmo.
- Słabości: (1) aplikacja działa spoza Google Play; (2) okres próbny zapisany tylko w telefonie – reinstalacja / wyczyszczenie danych liczy próbę od nowa.
- Do zrobienia:
  1. Play Console → Integralność aplikacji → Automatyczna ochrona (bez kodu; kopia spoza Play pokaże „pobierz z Google Play”).
  2. Próba powiązana z kontem Google (Play Integrity API / mały serwer) albo przynajmniej kopia zapasowa Androida dla license.json.
  3. Zmiana kodu recenzenta przed publiczną premierą.

## BO. Blokada aplikacji PIN-em (18.12.2026) – NIE ROBIĆ TERAZ, pomysł do omówienia
- Na początku (pierwsze uruchomienie / Profil) ustawienie PIN-u (4 cyfry), bez odcisku palca.
- Ekran PIN przy starcie aplikacji i po powrocie z tła; klawiatura numeryczna 0–9 na ekranie.
- Profil: ustaw / zmień / wyłącz PIN (opcjonalny).
- PIN zapisany jako skrót (hash z solą), nie jawnym tekstem.
- Zapomniany PIN: do ustalenia (kod odzyskiwania pokazany przy ustawianiu albo „zresetuj aplikację” = utrata danych).
- Opcjonalnie Android: ukrycie podglądu aplikacji na liście ostatnich aplikacji (FLAG_SECURE).

## BP. CMR – wysyłka jako JPG albo PDF (18.12.2026, zgłoszenie testera) – WPROWADZONE 19.12 (Android: okno z podglądem, JPG/PDF)
- Teraz: Android wysyła CMR zawsze jako PDF (czarno-biały „skan”), iPad (Codea) jako zdjęcia.
- Zmiana: zdjęcie robimy jak dotąd (obróbka na wygląd skanu bez zmian), a przy „Wyślij” pytanie:
  „Wyślij jako: [ JPG (zdjęcia) ] [ PDF (jeden plik) ]”.
  - JPG: każda strona osobnym plikiem, nazwy jak dotąd (…_001.jpg, _002.jpg).
  - PDF: wszystkie strony w jednym pliku, jak teraz na Androidzie.
- Ostatni wybór zapamiętany i podświetlony jako domyślny (jeden dotyk dla stałych przyzwyczajeń).
- Dotyczy CMR; Załadunek / Rozładunek zostają jako zdjęcia (do ustalenia, czy też dać wybór).

## KOLEJKA – stan na 18.12.2026
Zasada: najpierw test na iPadzie (Codea), dopiero po akceptacji przenosimy na Androida (nowy AAB, version_code 30+).
1. Zrobione w Codea, CZEKA NA TEST na iPadzie → potem do Androida:
   - BE wybór roku w kalendarzach dat ważności (zgłoszenie testera)
   - BG ekran Pauzy tygodniowe, BH zwijane menu z sekcją TACHOGRAF
   - BI Kalendarz pauz + Start/Koniec pauzy w oknie dnia
   - BQ 4. widok kalendarza na Pulpicie (pauzy), BR notatki – kiedy pokazać
   - BJ, BK, BM, BO (PIN), BS, BT – patrz „Wprowadzone w Codea 18.12.2026”
   - BL naprawa klawiatury (Nazwa firmy), „Pulpit” zawsze widoczny w menu
   - jeden plik językowy Lang_all.lua (tylko Codea)
2. Zapisane, czekają na „wprowadź” (nic nie robić bez zgody):
   - BP CMR jako JPG albo PDF (pytanie: czy Załadunek/Rozładunek też)
   - BN zabezpieczenie przed kopiowaniem – przed premierą płatnej wersji

## BQ. Pulpit – 4. widok kalendarza: pauzy (18.12.2026) – WPROWADZONE w Codea, czeka na test
- Dotknięcie nagłówka kalendarza na Pulpicie: tydzień → (tydzień trasy) → miesiąc → „Pauzy · Miesiąc” → tydzień.
- Widok pauz: dni pauzy jasnoczerwone, start ●, koniec ┤ (ciemnoniebieskie), bez tras i wpisów. Tylko kierowca.
- Okno dnia: „Rozpocznij pauzę” / „Zakończ pauzę” zaraz pod Bonus / Zaliczka (zapis do Kalendarza pauz).
  Te same nazwy w ekranie Kalendarz pauz.

## BR. Notatki – kiedy pokazać (18.12.2026) – WPROWADZONE w Codea, czeka na test
- Po zapisaniu nowej notatki (kierowca) okno „Przypomnienie” z ptaszkami (można kilka):
  ☐ Przed nową trasą  ☐ Po następnym uruchomieniu  ☐ Danego dnia (+ kalendarz)  → Pomiń / Zapisz.
- „Po następnym uruchomieniu” i „Danego dnia” – okno Przypomnienia przy starcie aplikacji
  (Usuń przypomnienie / Ignoruj = pokaże się znowu). „Danego dnia” pojawia się od wybranego dnia.
- Zapis: storage „kiero-remind” = lista {id, at}.

## BS. Kalendarz przy wyborze pauzy + linia do terminu oddania (18.12.2026) – czeka na „wprowadź”
- Kalendarz wyboru dnia przy dodawaniu / zmianie pauzy (Początek / Koniec pauzy) pokazuje stare pauzy
  tak jak Kalendarz pauz (jasnoczerwone dni, ● start, ┤ koniec), żeby nie wpisać pauzy na pauzę.
- Skrócona pauza z długiem: od dnia końca pauzy PRZERYWANA linia (ciemnoniebieska) po kafelkach
  najkrótszą drogą (w prawo do końca tygodnia, w dół do kolejnego tygodnia, …) aż do dnia terminu,
  tam OTWARTE kółeczko (bez wypełnienia) = „do kiedy oddać”.
  - Dzień kółeczka: dzień „zacznij oddawać najpóźniej” z BK (zwykle niedziela 3. tygodnia).
  - Gdy termin w następnym miesiącu – linia dochodzi do krawędzi kalendarza, ciąg dalszy po przewinięciu.
  - Gdy oddane – linia i kółeczko znikają.
- Dotyczy Kalendarza pauz, widoku „Pauzy” na Pulpicie i kalendarza wyboru pauzy.

## BO – uzupełnienie: zapomniany PIN (18.12.2026)
- Ekran PIN ma przycisk „Nie pamiętam PIN-u” → okno „Reset aplikacji”:
  usuwa WSZYSTKIE dane (trasy, notatki, pauzy, auta…) i PIN, aplikacja startuje od nowa.
  Podwójne potwierdzenie (np. wpisanie słowa RESET).
- PIN tylko lokalnie w aplikacji, bez internetu i bez odcisku palca.

## BO – uzupełnienie 2: PIN w Profilu (18.12.2026) – czeka na „wprowadź”
- Profil: na dole (nad „Wróć”) pełna szerokość „Włącz PIN” (niebieski); gdy włączony → „Wyłącz PIN” (wymaga wpisania PIN-u).
- Ekran PIN: prostokąt na środku, logo KierO u góry, tytuł, 4 kropki, klawiatura 1–9, 0, ←.
  - Włączanie: „Ustaw PIN” → „Powtórz PIN” (różne → „PIN-y się różnią”, od nowa) → „✓ PIN włączony”. Anuluj na dole.
  - Start aplikacji / powrót z tła: „Wpisz PIN”, na dole „Nie pamiętam PIN-u” → reset aplikacji.
- Podgląd: pin_podglad.png (makieta, nie zrzut z aplikacji).

## BT. Pulpit – widok „Pauzy”: informacja o pauzie w dolnym polu (18.12.2026) – czeka na „wprowadź”
- W widoku „Pauzy · Miesiąc” po zaznaczeniu dnia z pauzą dolne ciemne pole (tam gdzie notatki dnia) pokazuje:
  - dzień startu: „Start pauzy: Wt 01.12, 06:01”
  - dzień końca: „Koniec pauzy: Śr 02.12, 08:01 · razem 26 h (19 h za mało)”
    – regularna (≥ 45 h): „razem 52 h · regularna”; za krótka (< 24 h): „razem 20 h (za krótka na pauzę tygodniową)”
  - trwająca pauza: „Pauza trwa od Pt 18.12, 06:00 · 12 h 30 min”
  - dzień w środku pauzy: „Pauza: 01.12 06:01 – 02.12 08:01”
- Dni bez pauzy – jak teraz (notatki dnia).

## BT – zmiana (18.12.2026): pauza NIE koliduje z trasą (pauza jest częścią trasy) – bez blokad.
- Informacja o pauzie w dolnym polu dnia ma być też w zwykłym widoku (dni trasy), nie tylko w widoku „Pauzy”.
## BU. Dolne pole dnia na Pulpicie – więcej miejsca (18.12.2026) – czeka na „wprowadź”
- Teraz: tytuł dnia + maks. 4 wiersze (bonusy, zaliczki, koszty, notatki), reszta przewijana palcem.
- Propozycja:
  1. Kwoty w JEDNYM wierszu z ikonami: „★ 140 zł  − 250 zł  ± 100 zł” (zamiast osobnego wiersza na każdą).
  2. Pauza jednym wierszem (ikona ● + „Start pauzy 06:01” / „Koniec 08:01 · 26 h (19 h za mało)”).
  3. Notatki pod spodem.
  4. Zdjąć limit 4 wierszy – pole rośnie do dołu ekranu (na większych telefonach 6–7 wierszy).
  5. Wiersze ciaśniej (22 zamiast 25 pkt). Przewijanie palcem zostaje.

## Wprowadzone w Codea 18.12.2026 (czeka na test na iPadzie, potem Android): BJ, BK, BM, BO, BS, BT
- BT: wiersz o pauzie w dolnym polu dnia (start / koniec z sumą i „za mało” / trwa / środek) – układ pola bez zmian.
- BK: termin 23:59, „Zacznij oddawać najpóźniej” (suma długów z tym samym lub wcześniejszym terminem), dopisek o ≥ 9 h.
- BJ: okno przy starcie (po dokumentach i autach): Oddaj pauzę (≤ 7 dni / ALARM po terminie) z „Oddałem ✓” / „Ignoruj”;
  „Zacznij pauzę tygodniową najpóźniej …” gdy ≤ 24 h (ALARM po czasie, do 3 dni) z „Rozpocznij pauzę” / „Ignoruj”.
- BM: 2 skrócone pod rząd → „Musi być regularna + oddanie: 45 h + X = Y”, termin oddania = start następnej pauzy;
  „2 pauzy w tym tygodniu?” w historii.
- BS: przerywana linia od końca skróconej pauzy do dnia „zacznij oddawać najpóźniej” + otwarte kółeczko
  (Kalendarz pauz, widok Pauzy na Pulpicie, kalendarz wyboru pauzy); stare pauzy w kalendarzu wyboru.
- BO: PIN – Profil: „Language” na pół + „Włącz PIN / Wyłącz PIN”; Ustaw → Powtórz; blokada przy starcie
  i po ≥ 60 s w tle; 5 złych prób → 30 s przerwy; „Nie pamiętam PIN-u” → reset (2 potwierdzenia).
  PIN nie trafia do kopii zapasowej; przy przywracaniu kopii obecny PIN zostaje.

## BV. Poprawki pauz (18.12.2026) – WPROWADZONE w Codea, czeka na test
- Okno pauzy: przy 2 skróconych pod rząd pomarańczowa linia „2 skrócone pod rząd – oddaj razem z następną pauzą tygodniową”;
  „Zacznij oddawać najpóźniej” na czerwono, gdy godzina minęła.
- Wybór godziny pauzy: −/+ zmienia o 1 (minuty też, wcześniej co 5); dotknięcie liczby → wpisanie z klawiatury.
- Do decyzji: przełącznik w Profilu „Jeżdżę w transporcie międzynarodowym” (bez niego 2 skrócone pod rząd = „niedozwolone”).
- Do sprawdzenia przed premierą: interpretacja terminu oddania przy 2 skróconych (ITD / kadry).

## BW. Termin oddania – jaśniejszy dopisek (19.12.2026) – czeka na „wprowadź”
- Zamiast „termin Nd 20.12, 23:59” pisać pod „Zacznij oddawać najpóźniej: So 19.12, 20:59”:
  „by skończyć w terminie: Nd 20.12, 23:59”.
- Wszędzie: okno ostrzeżenia przy starcie, okno pauzy, karta pod kalendarzem pauz, ekran Pauzy tygodniowe.

## BX. Dwie skrócone pod rząd – start bloku (19.12.2026) – ZATWIERDZONE (liczyć ostrożnie), wprowadzić razem z BW
- Art. 8(6) 561/2006 (po 2020/1054): oddanie za dwie skrócone ma POPRZEDZAĆ następną pauzę tygodniową,
  a ta musi być regularna (45 h). Następna pauza tygodniowa: najpóźniej 144 h po końcu drugiej skróconej.
- Przykład: 27 h (zaległe 18 h) + 30 h kończona Pt 18:00 (zaległe 15 h) → blok 33 h + 45 h = 78 h bez przerwy.
- Teraz aplikacja: start bloku najpóźniej Cz 18:00 (koniec + 144 h).
- Propozycja (ostrożnie): oddanie przed pauzą tygodniową → start najpóźniej Cz 18:00 − 33 h = Śr 09:00.
- Decyzja: liczyć ostrożnie (start = koniec drugiej + 144 h − suma zaległych). Interpretację potwierdzić przed premierą.

## BY. Rozliczenie oddania długą pauzą – jedno pytanie o wszystkie skrócone (19.12.2026) – czeka na „wprowadź”
- Przypadek z testu: skrócone 27.11–28.11 (zaległe 18 h) i 03.12–04.12 (zaległe 20 h), potem 10.12 02:29–14.12 22:29 (116 h).
  116 h ≥ 45 h + 18 h + 20 h = 83 h → obie oddane, start przed 10.12 11:00 (144 h) i przed terminami 20.12 / 27.12. Zgodnie z przepisami.
- Teraz aplikacja tego nie widzi: 03.12 dalej „Do oddania 20 h”, linia do 27.12, ostrzeżenia.
- ZMIANA po uwadze (19.12): nie po cichu, tylko JEDNO pytanie po zakończeniu długiej pauzy (dziś pyta tylko o pierwszą):
  nadwyżka = długość − 45 h; bierze wszystkie niespłacone skrócone od najstarszej, każdą w całości, dopóki starcza nadwyżki
  i pauza zaczęła się przed ich terminem.
  Okno „Oddanie pauzy”: „Ta pauza trwała 116 h = 45 h regularnej + 38 h oddania + 33 h zapasu.
  Rekompensuje 2 ostatnie skrócone pauzy: 27.11 (18 h) i 03.12 (20 h). Oznaczyć obie jako oddane?”
  Przyciski: „Nie” / „Tak, obie oddane” (przy jednej: „Tak, oddane”). Po Tak obie „Oddano ✓ w pauzie 10.12–14.12”.
- To samo pytanie także po „Zmień koniec” istniejącej pauzy (tak można rozliczyć stare wpisy). Ręczne „Oddałem ✓” zostaje.
- Drobne: linia przerywana do następnego miesiąca rysuje się w pustym polu pod siatką (listopad, kolumna Pt) – uprościć.

## BZ. Pauzy u pracodawcy (19.12.2026) – czeka na „wprowadź”
- Pulpit wybranego pracownika (nie „Firma”): w menu sekcja TACHOGRAF jak u kierowcy – „Pauzy tygodniowe”, „Kalendarz pauz”.
  Osobne dane dla każdego pracownika (klucz emp-<id>-rests), pracodawca wpisuje i edytuje.
- Główny kalendarz pracownika: 4. widok „Pauzy · Miesiąc” (przełączanie jak u kierowcy).
- Okno dnia w kalendarzu pracownika: „Rozpocznij pauzę” / „Zakończ pauzę” pod Bonus/Zaliczka.
- Działa też pytanie o rozliczenie oddania (BY) i opisy BW/BX.
- Pulpit firmy – nowa pozycja menu „Pauzy do oddania”: spis wszystkich pracowników z niespłaconymi skróconymi pauzami:
  Nazwisko I. · pauza od–do · do oddania (zaległe + 9 h) · zacznij najpóźniej · termin; najpilniejsze na górze,
  czerwona ramka gdy ≤ 7 dni lub po terminie. Dotknięcie → okno tej pauzy u tego pracownika.
- Pracodawca nie dostaje okien ALARM przy starcie za pauzy pracowników (ma spis).

### Zasada od 19.12.2026: zmiany robimy na Androidzie po przetestowaniu; w Codea CMR zostaje jako zdjęcia (bez PDF).
### Wprowadzone w Codea 19.12.2026: BW, BX, BY, BZ (+ pasek z nazwiskiem pracownika na ekranach pauz)

## ANDROID v30 – co przenosimy (spis 19.12.2026)
Od v29 (naprawa PNG 16-bit) wszystko poniżej jest tylko w Codea. Main.lua i Lang_all.lua są wspólne,
więc przeniesienie = nowy AAB (version_code 30) + test na telefonie funkcji zależnych od LÖVE (klawiatura, wibracja, PIN, zapis).
- BE wybór roku w kalendarzu dat ważności
- BG/BH/BI menu zwijane + TACHOGRAF: Pauzy tygodniowe, Kalendarz pauz
- BL Pulpit zawsze widoczny w zwiniętym menu (+ poprawka klawiatury tylko dla iPada)
- BQ 4. widok kalendarza „Pauzy · Miesiąc”, Rozpocznij/Zakończ pauzę w oknie dnia
- BR notatki: przed trasą / po uruchomieniu / danego dnia
- BJ/BK ostrzeżenie o oddaniu przy starcie, „zacznij oddawać najpóźniej”, 23:59
- BM/BV dwie skrócone pod rząd, pauzy w jednym tygodniu, godziny co 1 + wpisywanie
- BO PIN (Profil, blokada po 60 s w tle, reset przy zapomnianym PIN)
- BS/BT stare pauzy i linia do terminu, info o pauzie w dolnym polu dnia
- Pełny opis pauzy pod Kalendarzem pauz; oddanie = zaległe + 9 h bez przerwy
- BW–BZ termin „by skończyć w terminie”, ostrożne liczenie dwóch skróconych, jedno pytanie o kilka pauz, pauzy u pracodawcy + „Pauzy do oddania”
Nie wchodzi: BN (zabezpieczenie przed kopiowaniem), BP (CMR JPG/PDF) – nie zrobione.

## CA. Profil → „Ustawienia” z alertami (19.12.2026) – WPROWADZONE w Codea (do testu), Android po teście
- Układ (19.12): Profil odchudzony – imię/nazwisko, [Language] [Ustawienia], [Tryb: Pracodawca] [O aplikacji], licencja, Wróć.
- Nowy ekran „Ustawienia”: OGÓLNE (Waluta, Lista kontrolna, Kopia zapasowa) · ALERTY PRZY STARCIE (przełączniki:
  Dokumenty kierowcy, Przegląd auta, Pauzy 24/45, Przypomnienia z notatek, Przed wyjazdem) · ALARM (Wibracja,
  Ostrzegaj wcześniej 7/14/30 dni) · BEZPIECZEŃSTWO (PIN) · na dole czerwone Resetuj + Wróć.
- Alert pauz nazywa się „24/45”.
- Zmiana 19.12: BEZ przełącznika „Wibracja” w Ustawieniach (sekcja ALARM = tylko „Ostrzegaj wcześniej 7/14/30”).
- Zmiana 19.12: przy zapisie notatki z zaznaczonym przypomnieniem (przed trasą / po uruchomieniu / danego dnia),
  gdy ten rodzaj alertu jest WYŁĄCZONY → duże okno: „Masz wyłączone przypomnienia z notatek – ta notatka się nie pokaże.
  Włączyć?” [Włącz] [Zostaw wyłączone]. To samo dla „Przed wyjazdem” i dla firmy (Przypomnienia firmy).
- Ustalenia 19.12 (wersja ostateczna):
  - Bez wyboru 7/14/30 – ostrzeżenie zawsze 30 dni. Sekcji ALARM nie ma.
  - Alerty (kierowca): Dokumenty kierowcy · Przegląd auta · 24/45 – pauzy tygodniowe · Przypomnienia z notatek
    („Przed wyjazdem” = „Przed nową trasą”, jeden przełącznik razem z „po uruchomieniu” i „danego dnia”).
  - Pracodawca: Karty paliwowe · Przeglądy aut floty · 24/45 – pauzy pracowników · Przypomnienia firmy.
  - ZABEZPIECZENIE DLA KAŻDEGO RODZAJU: gdy wpisujemy datę, której dotyczy wyłączony alert, od razu okno
    „Masz wyłączone powiadomienia o …. Włączyć?” [Włącz] [Zostaw wyłączone]:
    · dokument kierowcy z datą ważności → Dokumenty kierowcy
    · data przeglądu auta → Przegląd auta
    · karta (paliwowa itp.) z datą ważności → odpowiedni alert
    · nowa pauza tygodniowa (Rozpocznij / Dodaj pauzę) → 24/45
    · notatka z przypomnieniem → Przypomnienia z notatek
- Wcześniejsza wersja opisu poniżej:
- Przycisk „PIN” w Profilu zamieniamy na „Alerty” (obok Language) – zwalnia miejsce; PIN przenosimy do środka.
- Ekran „Alerty” (kierowca), przełączniki WŁ/WYŁ:
  PRZY URUCHOMIENIU
  - Dokumenty kierowcy – kończąca się ważność (30 dni)
  - Przegląd auta (30 dni)
  - Tachograf – oddanie pauzy i termin następnej pauzy tygodniowej
  - Przypomnienia z notatek (po uruchomieniu / danego dnia)
  - Notatki „Przed wyjazdem” (między trasami)
  ALARM
  - Wibracja przy alarmie
  - Ostrzegaj wcześniej: 7 / 14 / 30 dni (dokumenty, przegląd)
  BEZPIECZEŃSTWO
  - Blokada PIN: włącz / zmień / wyłącz
- Pracodawca: Karty paliwowe, Auta floty, Przypomnienia firmy, PIN.
- Wyłączenie alertu chowa tylko okno przy starcie; czerwone ramki na listach i okno przy wyborze auta/karty zostają.
- Razem z tym (BJ+): po terminie następnej pauzy tygodniowej pytanie „Nie masz wpisanej pauzy od … Zapomniałeś ją wpisać?”
  [Dodaj pauzę] [Rozpocznij pauzę teraz] [Ignoruj] – przy każdym starcie, aż do wpisania pauzy (bez limitu 3 dni).

## CB. Podstawa miesięczna (19.12.2026, pomysł kierowcy) – WPROWADZONE w Codea (do testu), Android po teście
- Start trasy (także starsza trasa): pytanie „Masz podstawę miesięczną? [Tak] [Nie]”, po Tak pole kwoty (np. 3600 zł);
  ostatnia kwota zapamiętana i wpisana przy następnej trasie.
- Podstawa liczona raz na miesiąc: na paragonie trasy linia „Podstawa (grudzień)” za każdy miesiąc trasy,
  a gdy w miesiącu kilka tras – tylko przy pierwszej. Trasa przez 2 miesiące = 2 linie.
- Paragon: podstawa ZAWSZE na samej górze listy kwot, przed Dniówkami; wchodzi do Sumy zarobionej.
- Także PDF, CSV, Podsumowanie (raz na miesiąc), u pracodawcy: podstawa przy pracowniku, Do wypłaty, Rozliczenia, Raporty.
- Kolejność prac: Codea (iPad) → test → Android.

## CC. „Podsumowanie moje”, podstawa z dniem wypłaty, „dodać do rozliczenia?”, waluty wpisów (19.12.2026) – WPROWADZONE w Codea (do testu), Android po teście
1. Menu TRASA I ROZLICZENIA: nowa pozycja pod „Podsumowanie” → „Podsumowanie moje”.
   Pokazuje wszystkie sumy, także to, czego NIE dodano do rozliczenia z firmą.
2. Start trasy – podstawa: „Masz podstawę miesięczną?” → Tak → dzień wypłaty podstawy (1–31) + kwota
   → „Dodać podstawę do rozliczenia?”
   - Tak: podstawa na samej górze rozliczenia, wliczona w Zarobione (jak teraz w CB).
   - Nie: podstawa liczy się tylko w „Podsumowanie moje”.
3. Każdy bonus, koszt do zwrotu i potrącenie pyta „Dodać do rozliczenia?”
   - Tak: wchodzi do Zarobione na pulpicie i do rozliczeń.
   - Nie: tylko „Podsumowanie moje”.
4. Pulpit, kafelek Zarobione: zamiana miejsc – duże „DO WYPŁATY” (złote), suma zarobiona na czerwono pod spodem;
   niżej „dni × stawka = suma” (same dniówki, bez bonusów).
5. Okno Zarobione: wiersz „Do wypłaty” czerwony i ok. 25% większy.
6. Bonus / koszt / potrącenie – wybór waluty: waluta użytkownika, EUR, GBP, CHF.
   Wpisy w innej walucie nie mieszają się z główną kwotą. W oknie rozliczenia pod „Do wypłaty”: kreska,
   potem osobny blok na każdą obcą walutę (bonusy, koszty, potrącenia, mała apla „Razem =”), do 3 bloków.
   To samo na paragonach (ekran, PDF).
7. Kafelek Zarobione na pulpicie przewijany w lewo/prawo (kropki-strony pod spodem):
   strona 1 – waluta użytkownika (do wypłaty / zarobione / dni × stawka),
   następne – po jednej na każdą obcą walutę z wpisami (EUR, GBP, CHF),
   ostatnia – „Podsumowanie moje”: ogół, także to, co poza rozliczeniem.
   + strona „UKRYTE” (prywatność): zamiast kwot duży napis UKRYTE. Propozycja: pierwsza z lewej,
     aplikacja pamięta ostatnio wybraną stronę – POTWIERDZONE 19.12 (kto ukryje, ma ukryte też po ponownym uruchomieniu);
     przy stronie UKRYTE okno Zarobione otwiera się normalnie po stuknięciu – do potwierdzenia.
Ustalenia (odpowiedzi 19.12):
A. Kafelek: „DO WYPŁATY” złote (duże), pod spodem suma zarobiona czerwona.
B. Podstawa za miesiąc trafia RAZ do trasy aktywnej w dniu wypłaty, a jeśli wtedy nie ma trasy – do najbliższej
   następnej trasy (np. dzień 4, poprzednia skończona 1, nowa od 7 → do trasy od 7). Trasa przez 2 miesiące
   → 2 podstawy, osobne wiersze „Podstawa (Grudzień)”, „Podstawa (Styczeń)”.
   Założenie: jeśli do następnego dnia wypłaty nie zacznie się żadna trasa, podstawa za ten miesiąc idzie
   tylko do „Podsumowanie moje” (nie kumuluje się).
   Podstawa wpada do rozliczenia DOPIERO od dnia wypłaty (np. 10.), nie od 1. dnia miesiąca:
   trasa 1–9.12 nie ma podstawy za grudzień; w trwającej trasie podstawa pojawia się na pulpicie 10.12.
C. Zaliczki tylko w walucie podstawowej, bez pytania o rozliczenie.
D. „Podsumowanie moje” = spis rozliczeń jak Historia tras; kliknięcie → szczegóły z eksportem do PDF.
E. Pracodawca: opcja podstawy przy każdym kierowcy + waluty wpisów (EUR/GBP/CHF).
CC – szczegóły wykonania: wpis ma e.cur (EUR/GBP/CHF) i e.off (poza rozliczeniem); trasa ma base, baseDay, baseIn=false.
Strona UKRYTE jest pierwsza z lewej; stuknięcie w kafelek otwiera Zarobione (na stronie „moje” – szczegóły Podsumowania moje).
Pracodawca: podstawa przy starcie trasy kierowcy (bez pytania o rozliczenie) + waluty wpisów; brak „Podsumowania moje”.

## CD. Okno dnia po dodaniu wpisu: „Zapisz” zamiast „Wróć” (19.12.2026) – WPROWADZONE w Codea (do testu), Android po teście
- Kalendarz → dzień → Dodaj bonus / zaliczkę / koszt → po zapisaniu pokazuje się okno „Bonusy w tym dniu”
  z przyciskiem „Wróć” na dole – mylące (wygląda, jakby wpis nie był zapisany).
- Jeśli w tym oknie coś zostało właśnie dodane → dolny przycisk „Zapisz” (zamyka okno, wpis już jest zapisany).
- Bez dodatkowej opcji usuwania – „Usuń bonus” jest już wyżej w oknie.

## CE. Rozliczenia: obce waluty w paragonie, nie pod przyciskami (19.12.2026) – WPROWADZONE w Codea (do testu), Android po teście
- Teraz linie EUR/GBP/CHF są pod paragonem i chowają się pod „Wypłacono…” / „Eksport do PDF”.
- Nowe miejsce: w paragonie, pod kropkowaną linią po „+ Koszty do zwrotu”, przed niebieskim polem „SUMA DO WYPŁATY”.
- Każda waluta osobno, waluty oddzielone linią (np. „EUR · Razem = 70,00 €” + rozbicie bonusy/zwroty/potrącenia).
- Paragon rośnie o wysokość walut; przyciski pod nim przesuwają się w dół. Bez walut – wygląd bez zmian.
- To samo w PDF (waluty nad niebieskim polem) i w „Podsumowanie moje”.

## CF. Podstawa w trwającej trasie (19.12.2026) – WPROWADZONE w Codea (do testu), Android po teście
- Rozliczenia trwającej trasy (Pulpit → dzień → „Trasa trwa ›”): przycisk „Podstawa miesięczna · X” / „Dodaj podstawę miesięczną”.
- Okno: Masz podstawę? Tak/Nie, kwota, dzień wypłaty, „Dodać do rozliczenia?” (kierowca), Anuluj / Zapisz.
- CE: w PDF waluty zostają pod niebieskim polem (strona PDF nie ma miejsca nad nim).

## CG. Uwagi 19.12 (wieczór) – WPROWADZONE w Codea (do testu), Android po teście
1. Podsumowanie (zwykłe): ekran się nie mieści przy walutach – przyciski zachodzą na paragon.
   Gotowa poprawka (niezastosowana): scratchpad/podsumowanie_fix.patch – okresy w jednym rzędzie,
   Wróć | Eksportuj PDF | CSV w jednym rzędzie na dole, ciaśniejsze wiersze walut.
2. Podsumowanie moje: w niebieskim polu „SUMA DO WYPŁATY” pod główną kwotą dopisać kwoty innych walut
   (np. „281,00 €”, „£150.00”), czcionka o połowę mniejsza od głównej kwoty, kolor biały, bez kresek między nimi.
   Niebieskie pole rośnie o te wiersze.
3. Pulpit (bez trasy): przycisk „Start trasy” → „START TRASY” drukowanymi, przycisk i napis ×1.25.
4. BŁĄD: Start trasy (np. od 10.12 do dziś) – nie ma pytania o podstawę.
   Przyczyna: po stuknięciu w „Wpisz stawkę dzienną” klawiatura zajmuje miejsce pytania „Masz podstawę miesięczną?”;
   wpisujesz stawkę i od razu „Dalej” → trasa startuje, pytanie nigdy się nie pokazuje.
   Poprawka: pierwsze „Dalej” przy otwartej klawiaturze tylko ją chowa i pokazuje pytania (pierwszy dzień, podstawa);
   drugie „Dalej” startuje trasę. Dotyczy też „Dodaj starszą trasę” i pracodawcy.
5. Błąd znaleziony przy teście: Podsumowanie (okres) liczyło „Zostało do wypłaty” z wpisami w obcych walutach
   i poza rozliczeniem → poprawione (aggregate liczy tylko wpisy w rozliczeniu).
6. Szczegółowo: notatka wpisu (bonus, zaliczka, koszt) pod nazwą, mniejsza, jasnoszara – WPROWADZONE w Codea.
7. Szczegółowo: pod „Do wypłaty” małymi „Razem EUR = …” dla każdej obcej waluty; lista wpisów nad podsumowaniem przewijana – WPROWADZONE w Codea.

## CH. Uwagi 19.12 (noc) – WPROWADZONE w Codea (19.12)
1. Start trasy / Podstawa: niebieskie pole kwoty podstawy puste → pokazać podpowiedź „Wpisz sumę podstawy” + symbol waluty (zł);
   podpowiedź znika, gdy zaczynasz pisać (jak przy stawce dziennej).
2. Zgłoszenie „suma za dniówki się nie zgadza” (Zarobione: 17 dni, Z dniówek 61 200 zł, Podstawa 7200 zł):
   - 61 200 / 17 = 3600 zł → w tej trasie zapisana stawka dzienna to 3600 zł (prawdopodobnie kwota podstawy wpisana w pole stawki).
   - Podstawa 7200 = 2 × 3600: listopad (dzień wypłaty 10.11 przed startem 03.12, żadna trasa go nie zabrała) + grudzień.
   Do decyzji: ostrzeżenie przy stawce dziennej > 1000 zł („Czy to na pewno stawka DZIENNA?”);
   oraz czy podstawa za miesiąc sprzed startu pierwszej trasy w aplikacji ma się liczyć.
3. NOWE „Edytuj trasę” (zamiast osobnych przycisków):
   - Menu TRASA I ROZLICZENIA: gdy trasa trwa → pozycja „Edytuj trasę” przed „Koniec trasy”.
   - Okno edycji: stawka dzienna, pierwszy dzień (pełna / kwota), podstawa (kwota, dzień wypłaty, w rozliczeniu),
     data startu, a dla zakończonej trasy także data końca. Anuluj / Zapisz – dniówki i podstawa przeliczają się od razu,
     bonusy/zaliczki/koszty zostają.
   - Pilnujemy: start nie może nachodzić na inną trasę; wpisy (bonusy itd.) muszą mieścić się w nowym zakresie dat
     – inaczej komunikat, jak przy końcu trasy („Późniejszy wpis w rozliczeniu · data”).
   - Propozycja: to samo okno dla zakończonych tras z Historii tras (przycisk „Edytuj trasę” w Rozliczeniach) – do potwierdzenia.
   - Przycisk „Podstawa miesięczna” w Rozliczeniach (CF) zostaje albo przechodzi do tego okna – do potwierdzenia.

## CI. Nowa koncepcja pulpitu – 3 ekrany pod kreską (20.12.2026) – WPROWADZONE w Codea
1. USUWAMY: menu „Podsumowanie moje” oraz stronę „Podsumowanie moje” w przewijanym kafelku zarobków.
2. Pole kalendarza na pulpicie przewijane w lewo/prawo (kropki pod spodem), 3 ekrany:
   - Ekran 1: kalendarz jak teraz.
   - Ekran 2: „Zarobione” – zawartość obecnego okna Zarobione wbudowana w pulpit
     (dni, suma zarobiona, podstawa, dniówki, bonusy, potrącenia, zaliczki, koszty, Do wypłaty,
     bloki walut, przyciski Bonus/Zaliczka/Koszty, Szczegółowo).
   - Ekran 3: „Mój Paragon” – rozliczenie skorygowane + przycisk „Edytuj”.
3. „Edytuj” (nowe okno): lista pozycji finansów trasy z przełącznikiem (X) ukryj/pokaż:
   Podstawa, Dniówki, Bonusy, Koszty, Zaliczki, EUR, GBP, CHF.
   + „Dodaj”: własna linijka z opisem, kwotą i walutą (np. „Internet – 60 zł”), doliczana do Mojego Paragonu.
   Po „Zapisz” Mój Paragon pokazuje rozliczenie tylko z zaznaczonych pozycji + własnych linijek.
Do ustalenia: patrz pytania 20.12.
Decyzje 20.12:
- USUWAMY pytanie „Dodać do rozliczenia?” wszędzie (bonusy, koszty, podstawa) – do rozliczenia idzie wszystko, jak dawniej.
- Start trasy: NOWE osobne okno „Podstawa miesięczna” przed stawką dzienną:
  „Masz podstawę miesięczną?” Tak/Nie → Tak: kwota, dzień wypłaty, „Dodać podstawę do zarobków z tej trasy?” Tak/Nie.
- Kolejna podstawa w trakcie trasy (minął dzień wypłaty) – PROPOZYCJA (czeka na decyzję):
  a) trip.baseMonths: lista potwierdzonych podstaw {miesiąc, kwota}; start z „Tak” = pierwsza pozycja.
  b) Gdy w trasie minie dzień wypłaty → przy uruchomieniu okno: „Dzień wypłaty podstawy · 6.01.
     Dodać podstawę za styczeń (3600 zł) do tej trasy?” [Tak] [Nie] [Zmień kwotę].
     Gdy aplikacja nie była włączana – pytanie przy następnym uruchomieniu lub najpóźniej przy „Koniec trasy”.
  c) W „Edytuj trasę” lista podstaw z miesiącami: dodaj / usuń / zmień kwotę.
  d) Ustawienia podstawy (kwota, dzień) zapamiętane – przy następnej trasie już wpisane.

## CJ. Pola kwot – dotknięcie czyści (20.12.2026) – WPROWADZONE w Codea
- Każde pole kwoty/dnia z klawiaturą liczbową: dotknięcie pola czyści wartość, wpisujesz od nowa i potwierdzasz OK/Zapisz na dole
  (stawka, pierwsza/ostatnia dniówka, podstawa, dzień wypłaty, bonus/zaliczka/koszt, raty, Edytuj trasę).
- Pola tekstowe (notatki, nazwy) – bez zmian, czeka na decyzję.
Odpowiedzi 20.12 (CI):
1. Własna linijka w Moim Paragonie: wybór rodzaju jak w oknie „Koszty” (firma oddaje / potrącenie itd.) + opis, kwota, waluta.
2. Usunąć WSZYSTKIE pytania „Dodać do rozliczenia?” (bonusy, koszty, podstawa przy edycji) – wszystko idzie do rozliczenia.
3. Ekran Zarobione w polu kalendarza – przewijany w górę/dół, przyciski na dole.
4. Mój Paragon: Eksport do PDF + „Szczegóły” – podgląd paragonu na cały ekran.
5. Mój Paragon tylko dla trwającej trasy. Historia tras bez zmian.
6. Pracodawca: tylko kalendarz + Zarobione (bez Mojego Paragonu).

## CK. Uwagi 20.12 – WPROWADZONE w Codea
1. Mój Paragon → „+ Dodaj linijkę”: kolejność opis (np. Internet) → kwota (+waluta) → „Czyje to pieniądze?”
   tylko 2 opcje jak w „Dodatkowe koszty”: „Koszt do zwrotu · firma oddaje” (+) i „Potrącenie · firma odejmuje od pensji” (−).
   „Twój koszt · nikt nie oddaje” – usunięty w Moim Paragonie.
   „Szczegóły” (cały ekran) + PDF: każda własna linijka osobno: „Do zwrotu: Internet +35,00 €” / „Potrącenie: Internet −35,00 €”
   (także w obcej walucie).
2. Ekran Zarobione (pulpit): dwa kafelki „Dni w trasie” + „Suma zarobiona” → jeden niski pasek:
   lewo „DNI W TRASIE 18”, pionowe kropki, prawo suma samych dniówek; pod spodem małym czerwonym „18 × 350 zł =”.
   (Suma zarobiona jest niżej w rozpisce – nie powtarzamy.)

## CL. Mój Paragon – nowy układ w 4 blokach (20.12.2026) – WPROWADZONE w Codea
Tylko Mój Paragon (Szczegóły na cały ekran + PDF); zwykłe Rozliczenia bez zmian.
Nagłówek 3 linie: rejestracja | imię nazwisko; start – koniec/dziś; „18 dni × 360,00 zł”.
1. ZAROBEK PODSTAWOWY: dniówki (n × stawka), podstawa (miesiące) → Razem
2. BONUSY I POTRĄCENIA (waluta główna) → SUMA ZAROBIONA
3. ROZLICZENIE Z FIRMĄ: zaliczki, koszty do zwrotu, własne linijki w walucie głównej → Razem
4. Każda obca waluta osobno: bonusy, zwroty, potrącenia, własne linijki → Razem
DO WYPŁATY = blok 2 + blok 3, pod spodem kwoty obcych walut. Ukryte/puste bloki nie są pokazywane.

## CM. Mój Paragon – bez pozycji z zerem (20.12.2026) – WPROWADZONE w Codea
- Ekran Mój Paragon i „Szczegóły”/PDF: wiersze z kwotą 0 nie są pokazywane; puste bloki znikają.
- Bez bonusów i potrąceń: „= SUMA ZAROBIONA” od razu pod zarobkiem podstawowym; jedna pozycja w bloku 1 – bez „= Razem”.

## CN. Nowy układ paragonu – zwykły paragon i Mój Paragon (20.12.2026) – WPROWADZONE w Codea
- Jeden wspólny model (K.receiptModel) dla: ekranu Rozliczenia, okna „Koniec trasy”, Mojego Paragonu
  (strona 3 pulpitu i „Szczegóły”) oraz PDF.
- Nagłówek: rejestracja | imię i nazwisko; daty „start – koniec / dziś”; „n dni × stawka”
  (+ pierwsza/ostatnia dniówka małym, gdy inna).
- Bloki: ZAROBEK (dniówki, podstawy, każdy bonus „+ Bonus: opis”, każde „− Potrącenie: opis”,
  „= SUMA ZAROBIONA”), ROZLICZENIE Z FIRMĄ („− Zaliczka: …”, „+ Do zwrotu: …”, „= Razem”),
  TWÓJ KOSZT (INFO), potem każda obca waluta osobno z „= Razem”.
- Pozycja bez opisu → data, np. „+ Bonus (12.12)”. Kolory: bonus żółty, potrącenie/zaliczka czerwony, zwrot zielony.
- Własne linijki Mojego Paragonu wchodzą do bloków jak zwykłe pozycje. Pozycje z zerem i puste bloki znikają.
- Rozliczenia: paragon przewijany, przyciski zawsze widoczne pod nim. Po wypłacie w niebieskim polu:
  Wypłata łączna / Wypłacono / Zostało do wypłaty.
- Okno „Koniec trasy”: przy ponad 9 pozycjach – zbiorczo („+ Bonusy (4)”), żeby zmieścić przyciski.
- Podsumowanie okresu (Podsumowanie) – bez zmian.

## CO. Błąd: podstawa włączona w „Edytuj trasę” nie pokazywała się (20.12.2026) – POPRAWIONE w Codea
- Trasa bez podstawy → Edytuj trasę → Podstawa „Tak” + kwota + dzień → Zapisz: lista miesięcy była pusta.
- Teraz przy pustej liście miesiące wyliczają się od startu trasy (jak przy starcie z podstawą).
- Zmiana kwoty podstawy: miesiące ze starą kwotą dostają nową.

## CP. Podstawa bez dnia wypłaty (20.12.2026) – WPROWADZONE w Codea
1. Start trasy: „Masz podstawę miesięczną?” → Tak → kwota → „Dodać podstawę do tej trasy?” Tak/Nie.
   Bez pytania o dzień wypłaty. Podstawa dostaje miesiąc startu trasy („Podstawa (Grudzień)”).
   Następna trasa: aplikacja pamięta ostatnią kwotę i podpowiada ją w polu (można zmienić / „Nie”).
2. Koniec automatycznego liczenia miesięcy i pytań przy uruchomieniu („minął dzień wypłaty podstawy…”).
   Każda podstawa to osobna linijka z miesiącem; dwie podstawy → „Podstawa (Styczeń)”, pod nią „Podstawa (Luty)”.
3. Edytuj trasę → Podstawa Tak → kwota → Zatwierdź → okno informacyjne:
   „Podstawa dodana: Grudzień 3600 zł. Podstawę możesz wyłączyć z rachunku w Mój Paragon.
    Drugą podstawę (kolejny miesiąc) dodasz w Edytuj trasę → Dodaj kolejną podstawę.” [OK]
4. Edytuj trasę: lista podstaw (miesiąc + kwota, × usuń) i przycisk „Dodaj kolejną podstawę”
   → kwota (podpowiedź: ostatnia) + miesiąc (domyślnie następny po ostatnim, ‹ › do zmiany).
5. Stare trasy z dniem wypłaty: zachowują już wyliczone miesiące, dzień przestaje być używany.
6. Mój Paragon → Edytuj: przy „Podstawa” strzałka › → rozwija listę podstaw tej trasy
   (Styczeń, Luty, Marzec…), każda z własnym przełącznikiem (X). Można wyłączyć jedną, kilka albo wszystkie.
   Główny przełącznik „Podstawa” = wszystkie naraz. Zapis: my.hide.baseMonths={["2027-1"]=true,…}.

## CQ. Zarobione na pulpicie – pasek dni (20.12.2026) – WPROWADZONE w Codea
- Usunięte: kropki i czerwone „18 × 360,00 zł =” po prawej. Teraz: „18 × 360,00 zł” (stawka czerwona) przy liczbie dni.

## Android 1.0 (32) – 20.12.2026
- AAB zbudowany z aktualnych plików Codea (Main.lua, Lang_all.lua identyczne – sprawdzone w paczce).
- Zawiera wszystko do CQ włącznie (CA–CQ). Od teraz Android = Codea; dalsze poprawki robimy na Androidzie.

## CR. Nowy wygląd menu – większe (20.12.2026) – WPROWADZONE w Codea (patrz CS)
- Opinia testerów: obecne menu za drobne. Projekt: menu_projekt.png.
- A. Menu na cały ekran: na górze niebieski pasek „Trasa w toku · 18 dni · auto → Pulpit ›”,
  pod nim 6 dużych kafelków 2×3 z ikoną: Trasa i rozliczenia, Tachograf i pauzy, Notatki,
  Auta i dokumenty, CMR i zdjęcia, Profil i ustawienia. Czerwona kropka = alarm (np. pauza do oddania).
- B. Dotknięcie kafelka → duża lista (wiersze ~62 px, napisy 20 pt), u dołu „‹ Wróć do menu”.
  Koniec trasy na czerwono, aktualny ekran na niebiesko.

## CS. Większe okna, błysk klawiszy, nowe menu (20.12.2026) – WPROWADZONE w Codea, do testu
- Okna wyskakujące (bonus, zaliczka, koszty, notatka dnia, start/koniec/edycja trasy, kalendarze…):
  na cały ekran (ciemne tło), całe okno powiększone ok. ×1,3 – większe napisy i przyciski.
  Dotyk przeliczany na powiększenie (K.popXf / K.xf). Okna już szerokie (listy) bez zmian.
- Klawiatura cyfr: cyfry wyśrodkowane, większe (19 pt); dotknięcie → jasnoszary blask, gaśnie ~0,3 s.
- Menu (projekt CR): na cały ekran, pasek „Trasa w toku → Pulpit ›”, 6 kafelków z ikonami,
  czerwona kropka = alarm pauz; kafelek → duża lista pozycji („Koniec trasy” czerwony),
  „‹” / „‹ Wróć do menu” wraca do kafelków. Grupa z jedną pozycją (Notatki) otwiera ją od razu.
  Pracodawca: te same kafelki (Firma, kierowca, Tachograf, Notatki, Profil i ustawienia).

## CT. Wspólny zapis walut (20.12.2026) – WPROWADZONE w Codea
- Wszystkie waluty: kwota, przecinek, spacja, symbol na końcu: 70,00 € · 30,00 £ · 350,00 zł · 25,00 CHF.
- Zmiana tylko w Lang.lua (CURRENCIES: GBP bez „before”, GBP i CHF z przecinkiem).
- Sprawdzone: przypomnienie „po następnym uruchomieniu” zostaje po końcu trasy i pokazuje się przy kolejnym pełnym uruchomieniu (po alarmach).

## CU. Trwająca pauza a koniec/start trasy (20.12.2026) – pkt 1 WPROWADZONY w Codea
Stan obecny (sprawdzone w kodzie):
- Pauzę można włączyć w trasie i po jej końcu. Gdy pauza trwa, nie ma żadnego osobnego alertu
  (alarmy przy starcie dotyczą tylko zaległych godzin i terminu następnej pauzy tygodniowej).
- Nowej trasy NIE da się zacząć w dniu, w którym skończyła się poprzednia („W tych dniach byłeś już w trasie”).
- Start nowej trasy przy trwającej pauzie: brak sprawdzenia, pauza dalej „trwa”.
Propozycja:
1. Start trasy przy trwającej pauzie → okno „Trwa pauza od …, razem X h. Zakończyć pauzę?”
   [Zakończ teraz] [Inna godzina] [Wróć].
2. Przy uruchomieniu aplikacji, gdy pauza trwa → mała informacja „Pauza trwa od … · X h” (bez alarmu).
3. Ten sam dzień: zostaje zakaz (dzień końca liczy się do starej trasy) – albo pozwolić startować
   od dnia następnego automatycznie podpowiadając datę.
Decyzja (20.12): pkt 1 – start trasy przy trwającej pauzie: okno „TRWA PAUZA · od … · RAZEM X H ·
ZAKOŃCZYĆ PAUZĘ PRZED STARTEM TRASY?” [Zakończ pauzę teraz] [Zacznij trasę z pauzą] [Wróć].
„Zacznij trasę z pauzą” → okno UWAGA! ⚠ ZACZYNASZ TRASĘ Z USTAWIONĄ PAUZĄ [OK, dalej] [Wróć].
Pkt 2 i 3 – bez zmian (zakaz startu w dniu końca poprzedniej trasy zostaje).

## CV. Notatka na paragonie (20.12.2026) – WPROWADZONE w Codea
- Mój Paragon → Edytuj: pod „+ Dodaj linijkę” przycisk „+ Dodaj notatkę” (np. „przejechane 239 km”).
  Gdy notatka jest: ✎ tekst (klik = edycja) i ✕ (usuń). Zapis przyciskiem „Zapisz”.
- Notatka pokazuje się pod niebieskim polem „Do wypłaty” jako ciemnoszara apla, biały tekst drukowanymi:
  Mój Paragon (pulpit i Szczegóły), zwykły paragon (Rozliczenia, koniec trasy) i PDF.
- Notatka należy do trasy (trip.my.note) – zostaje w historii.

## CW. Kafelek zarobków – strona ukryta (20.12.2026) – WPROWADZONE w Codea
- Zamiast napisu „ZAROBIONE / UKRYTE” logo KierO na środku kafelka.

## CX. „Czucie” pól kwoty (20.12.2026) – WPROWADZONE w Codea
- Wspólne pole K.amountField we wszystkich okienkach z klawiaturą (bonus, zaliczka, koszty, raty wypłaty,
  własna linijka, podstawa, stawka/pierwsza/ostatnia dniówka, Edytuj trasę).
- Aktywne pole: niebieska ramka, jaśniejsze tło, migający kursor (za cyframi, przed „zł”).
- Puste: szara podpowiedź „Wpisz kwotę” za kursorem. Dotknięcie pola świeci jak klawisz i czyści wartość.

## CY. Przewijanie stron pulpitu za palcem (20.12.2026) – WPROWADZONE w Codea
- Pole pod kreską (kalendarz · Zarobione · Mój Paragon): strona przesuwa się razem z palcem,
  obok wjeżdża sąsiednia; po puszczeniu płynnie dosuwa się (0,22 s) albo wraca.
- Na pierwszej/ostatniej stronie przesuwa się z oporem. Na tablecie boki poza kolumną są zasłonięte.
- Kafelek zarobków (mały) – bez zmian (zmiana strony po przesunięciu).

## CZ. Mój Paragon po końcu trasy (20.12.2026) – WPROWADZONE w Codea
- Jedna historia tras. W Rozliczeniach (trwająca i zakończona trasa, kierowca) zakładki
  [Rozliczenie | Mój Paragon]. Mój Paragon: paragon po korektach + Edytuj + Eksport do PDF.
- „Wypłacono” / „Częściowo rozliczone” tylko na oryginale.
- Mój Paragon zakończonej trasy liczony na dzień końca trasy (podstawy, daty własnych linijek).
- Do decyzji: znaczek „✎ Mój Paragon” na karcie w Historii, przełącznik Oryginał/Mój w Podsumowaniu.

## DA. „Czucie” pól tekstowych (20.12.2026) – WPROWADZONE w Codea
- Wspólne pole K.textArea: niebieska ramka, jaśniejsze tło, migający kursor za ostatnim znakiem,
  szara podpowiedź gdy puste; tekst zawija się, widać zawsze koniec.
- Notatki do bonusu/zaliczki/kosztów, notatka i opis linijki w Mój Paragon, treść i tytuł w Notatkach,
  lista kontrolna, okno „Wpisz…”, imię i nazwisko w Profilu (ramka tylko na aktywnym polu).

## DB. Kafel „Zasada 56 dni” (20.12.2026) – WPROWADZONE w Codea
- Menu → Tachograf i pauzy: na górze kafel: ZASADA 56 DNI · duże „56 DNI WSTECZ”,
  „Sprawdzą od tej daty” (dziś − 56 dni), „Dzisiejszy dzień sprawdzą do” (dziś + 56 dni),
  „Na kontroli drogowej nie sprawdzą dni sprzed ….” + pod spodem „Rozp. (UE) 165/2014, art. 36 (zm. 2020/1054)”.
  Ciekawostka – tylko informacja (bez kliknięcia).

## Android 1.0 (33) (20.12.2026) – zbudowane
- Wszystkie zmiany z Codea od wersji 32: CS (menu kafelki, pełnoekranowe okna, blask klawiszy), CT waluty,
  CU pauza przy starcie trasy, CV notatka na paragonie, CW logo w kafelku, CX pole kwoty, CY przewijanie
  za palcem, CZ Mój Paragon w Rozliczeniach, DA pola tekstowe, DB kafel 56 dni.
- Main.lua, Lang.lua, Lang_all.lua w AAB identyczne z codea/.

## DC. Własne linijki oznaczone ✎ (21.12.2026) – WPROWADZONE w Codea
- W Mój Paragon (ekran, Szczegóły, PDF) własne linijki mają „✎” przed nazwą – odróżniają się od
  kosztów/bonusów dodanych w kalendarzu (te są też w oryginalnym rozliczeniu). W PDF bez znaczka.

## DD. Błąd: nie dało się przewinąć Zarobione / Mój Paragon (21.12.2026) – POPRAWIONE w Codea
- Przyczyna (od CY): w czasie przesuwania stron rysowana była też sąsiednia strona i przewijanie
  „łapało” jej stan; niezakończony chwyt blokował potem każde przewijanie w pionie.
- Poprawka: bieżąca strona rysowana jako ostatnia; nowe dotknięcie zawsze zaczyna przewijanie.

## DE. „Wróć” w menu o jeden krok (21.12.2026) – ZROBIONE (Codea)
- Ekran otwarty z listy grupy menu (np. Auta i dokumenty → Auta) – „Wróć” otwiera z powrotem listę tej grupy, nie Pulpit.
- Grupy z jedną pozycją (np. Notatki) i „Pulpit” – bez zmian (Wróć na Pulpit).
- Do Androida przy następnym buildzie (34).

## DF. Pracodawca – data ważności nowej karty (21.12.2026) – ZROBIONE (Codea)
- Potwierdzone: przy nowym aucie w karcie kierowcy pytanie „Przegląd do” (można „Pomiń”); przy nowej karcie nie było pytania o ważność.
- Teraz „+ Dodaj kartę” w kartach kierowcy → od razu „Ważna do” (Anuluj / Bez daty / OK).

## DG. „Tylko w Mój Paragon” zamiast „Dodaj linijkę” (21.12.2026) – ZROBIONE (Codea)
- Bonus / Dodatkowe koszty w kalendarzu: na ekranie waluty przełącznik „✎ Tylko w Mój Paragon – Nie do rozliczenia z firmą.” (nie u pracodawcy).
- Taki wpis: nie liczy się do rozliczenia, obcych walut ani liczników BONUS/KOSZTY; w Mój Paragon z „✎”. W oknie wpisu dnia napis „✎ Tylko w Mój Paragon”.
- „+ Dodaj linijkę” usunięte z edycji Mój Paragon (zostaje „+ Dodaj notatkę” i podpowiedź).
- Dawne własne linijki przenoszone automatycznie do wpisów trasy (dzień: dziś lub koniec trasy).

## DH. Data przeglądu / ważności karty – dobrowolna (21.12.2026) – ZROBIONE (Codea)
- Po dodaniu nowego auta (start trasy, Auta, karta kierowcy u pracodawcy) i nowej karty (karty kierowcy) najpierw pytanie:
  „Data przeglądu auta / Data ważności karty – Chcesz teraz dodać datę? Możesz to zrobić też później.” → Nie teraz / Tak, dodaj.
- Kalendarz otwiera się tylko po „Tak, dodaj”. „Edytuj przegląd” działa jak dawniej (od razu kalendarz).

## Android 1.0 (34) – 21.12.2026 – ZBUDOWANE
- Zawiera DC (✎ własne wpisy), DD (przewijanie Zarobione / Mój Paragon), DE (Wróć w menu), DF, DG (Tylko w Mój Paragon), DH (data przeglądu / karty jako wybór).
- Main.lua, Lang.lua, Lang_all.lua w AAB identyczne z codea/.

## DI. Paragony linijka po linijce + „Dodaj bonus / koszt” w Mój Paragon (22.12.2026) – ZROBIONE (Codea)
- Koniec trasy: paragon zawsze z każdą pozycją osobno (bez zbiorczych „Bonusy (5)”), okno przewijane, przyciski zawsze widoczne.
- PDF: zbiorczo dopiero przy > 46 linijkach (mniejsza czcionka zamiast skracania).
- Edycja Mój Paragon: lista wpisów „Tylko w Mój Paragon” (2 + „+N więcej”, ✕ usuwa) i „+ Dodaj bonus / koszt”:
  opis → kwota i waluta → „Co to jest?”: Bonus / Koszt do zwrotu (firma oddaje) / Potrącenie (firma odejmuje) / Twój koszt (nikt nie oddaje).
- Takie wpisy są w Mój Paragon razem z wpisami z kalendarza (✎), nie w rozliczeniu z firmą. Zapis po „Zapisz”, „Anuluj” cofa.

## DJ. Eksport na stronie Zarobione + menu „Rozliczenia tras” (23.12.2026) – ZROBIONE (Codea)
- Pulpit, strona Zarobione: „Szczegółowo” na pół z „Eksport do PDF” (paragon rozliczenia trwającej trasy).
- Menu Trasa i rozliczenia: nowa pozycja „Rozliczenia tras” (pod Historia tras) – karty tras jak w historii (daty, dni, SUMA DO WYPŁATY),
  dotknięcie → Rozliczenia z zakładkami Rozliczenie / Mój Paragon; „Wróć” wraca do listy. Bez „Usuń trasę z historii”.

## DK. Szczegóły trasy – wpisy „Tylko w Mój Paragon” oznaczone (23.12.2026) – ZROBIONE (Codea)
- Zgłoszenie: Szczegóły trasy pokazywały wpisy Mój Paragon (Opłaty 140/150 zł, Telefon 45 €) jak zwykłe, a podsumowanie ich nie liczyło.
- Teraz: „✎ Koszt do zwrotu”, kwota szara, pod spodem złotym „Tylko w Mój Paragon · opis”.

## Android 1.0 (35) – 23.12.2026 – ZBUDOWANE
- Zawiera DI (paragony linijka po linijce, Dodaj bonus / koszt w Mój Paragon), DJ (Eksport PDF na Zarobione, menu Rozliczenia tras), DK (Szczegóły – wpisy Mój Paragon oznaczone).
- Main.lua, Lang.lua, Lang_all.lua w AAB identyczne z codea/.

## DL. Dni × dniówka we wszystkich podglądach (24.12.2026) – ZROBIONE (Codea)
- „Z dniówek (21 × 360,00 zł)” / „Dniówki (21 × 360,00 zł)”: strona Zarobione na pulpicie, okno Zarobione, Szczegóły trasy, stary paragon, PDF (także stary układ).
- Okno Zarobione: kafelek DNI W TRASIE „21 × 360,00 zł” (stawka czerwona, jak na pulpicie).
- Przy różnych stawkach (pierwszy / ostatni dzień) tylko liczba dni: „Dniówki (21)”. Paragon i Mój Paragon miały to już wcześniej.

## Android 1.0 (36) – 24.12.2026 – ZBUDOWANE
- Zawiera DL (dni × dniówka we wszystkich podglądach). Main.lua, Lang.lua, Lang_all.lua w AAB identyczne z codea/.

## DM. iOS – projekt Xcode z eksportu Codea (02.01.2027) – ZROBIONE, czeka na test na Macu
Eksport Codea → Xcode (Codea Runtime 4). Pliki Codea w eksporcie = Android 36, oprócz Lang.lua
(na iPadzie stara wersja waluty GBP/CHF – podmienić na iPadzie).
1. `K.iosLicense()` (Main.lua): te same zasady co love/license.lua (14 dni kierowca, 7 dni pracodawca,
   zakup jednorazowy, ochrona przed cofaniem zegara), stan w storage.global "kiero-license"
   (Resetuj go nie kasuje). Włącza się tylko, gdy istnieje klasa KierOStore (aplikacja z Xcode);
   w Codea na iPadzie i na Androidzie bez zmian.
2. `K.drawPaywall(top)`: ekran zakupu jak na Androidzie (Kup · cena, Przywróć zakup, przejście do
   drugiego trybu, Nie teraz). Bez „Mam kod dostępu” – recenzenci Apple kupują w piaskownicy.
3. Nowe teksty (13 języków): Łączenie z App Store…, App Store jest niedostępny…, Nie znaleziono
   zakupu na tym koncie Apple.
4. KierO/ios: KierOStore.swift (StoreKit 2), SceneDelegate.swift (projekt z kopii w Application
   Support, dane zostają), Info.plist + InfoPlist.strings (zgody w 14 językach), PrivacyInfo.xcprivacy,
   Bundle ID com.kreatywnytomekgames.kiero, tylko pion, make_xcode.sh → ios/build/KierO-iOS.zip.
5. UWAGA: eksport zawierał .carbide_store_default.json z danymi testowymi z iPada – nie trafia do paczki.
