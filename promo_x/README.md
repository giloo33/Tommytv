# promo_x – promocja gry TommyTV na X

Codziennie zbiera tematy dnia, prosi Claude o propozycje postów promujących grę,
**Ty je akceptujesz**, a aplikacja publikuje je o wybranych godzinach przez oficjalne X API.

```
collect (trendy) ─► propose (Claude) ─► review (Ty) ─► publish (X API) ─► stats ─┐
       ▲                                                                         │
       └──────────── wyniki wcześniejszych postów wracają do generatora ◄────────┘
```

## Instalacja

```bash
cd promo_x
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env          # uzupełnij klucze
cp topics.example.txt topics.txt   # opcjonalnie
```

1. **Claude:** `ant auth login` (logowanie w przeglądarce) albo `ANTHROPIC_API_KEY` w `.env`.
2. **X (OAuth 2.0):** console.x.com → *Apps* → Twoja aplikacja → **Settings** →
   ustawienia uwierzytelniania użytkownika: uprawnienia **Read and write**, typ
   **Web App, Automated App or Bot** (confidential client), Callback URI
   `http://localhost:8080/callback`, Website URL = link do Google Play. Potem w
   *Keys & Tokens → OAuth 2.0 keys* skopiuj **Client ID** i **Client Secret** do `.env`.
   Następnie jednorazowo: `python -m tommypromo auth` (instrukcja na ekranie).
   (Nowe aplikacje X nie mają już OAuth 1.0a, a Consumer Key/Access Token nie są potrzebne.)
3. Uzupełnij **`game_profile.md`**: link do sklepu, opis, ton. AI pisze tylko na jego podstawie.

## Użycie

| Komenda | Co robi |
|---|---|
| `python -m tommypromo auth` | jednorazowe połączenie z kontem X |
| `python -m tommypromo daily` | pobiera trendy i generuje propozycje (rano) |
| `python -m tommypromo review` | przeglądasz: akceptuj / edytuj / odrzuć, ustawiasz godzinę i obrazek |
| `python -m tommypromo publish` | publikuje zatwierdzone posty, których godzina minęła |
| `python -m tommypromo list [--status approved]` | podgląd kolejki |
| `python -m tommypromo stats` | pobiera polubienia/wyświetlenia (jeśli plan API pozwala) |

Domyślnie `DRY_RUN=true`: `publish` tylko wypisuje, co by opublikował.
Gdy wszystko wygląda dobrze, ustaw `DRY_RUN=false`.

### Automat (cron, Linux/macOS)

```cron
0 8 * * *    cd ~/Tommytv/promo_x && .venv/bin/python -m tommypromo daily   >> data/log.txt 2>&1
*/15 * * * * cd ~/Tommytv/promo_x && .venv/bin/python -m tommypromo publish >> data/log.txt 2>&1
0 22 * * *   cd ~/Tommytv/promo_x && .venv/bin/python -m tommypromo stats   >> data/log.txt 2>&1
```

Rano o 8:00 powstają propozycje. Ty robisz `review` przy kawie, a publikacja dzieje się sama.

## iPad + GitHub Actions (bez komputera)

Program działa w chmurze GitHuba. Wszystko robisz w Safari na github.com:

```
8:07   GitHub tworzy zgłoszenia (Issues) z propozycjami postów
       ↓ Ty odpisujesz w komentarzu: ok / ok 18:30 / ok teraz / tekst: ... / nie
co 15 min  GitHub publikuje zatwierdzone posty i zamyka zgłoszenie z linkiem do posta
21:37  GitHub pobiera statystyki (wracają do generatora)
```

**Jednorazowa konfiguracja** (repozytorium → **Settings → Secrets and variables → Actions**):

| Zakładka | Nazwa | Wartość |
|---|---|---|
| Secrets | `ANTHROPIC_API_KEY` | klucz z platform.claude.com (API keys) |
| Secrets | `X_CLIENT_ID` | Client ID z konsoli X |
| Secrets | `X_CLIENT_SECRET` | Client Secret z konsoli X |
| Secrets | `STATE_KEY` | długie losowe hasło (np. „silne hasło” z aplikacji Hasła); szyfruje token X |
| Variables | `DRY_RUN` | `true` na próbę, potem `false` |

Potem:
1. **Actions → Promocja na X → Run workflow → `polacz-z-x`**. Powstanie zgłoszenie
   z linkiem, a akcja **czeka 10 minut** na Twój komentarz. Otwórz link w nowej karcie,
   zatwierdź na X i **w ciągu 30 sekund** wklej adres `localhost…` z paska jako komentarz
   (tyle X daje na wymianę kodu).
2. **Run workflow → `propozycje`**. Powstaną zgłoszenia z postami. Odpisz `ok teraz` pod jednym.
   W trybie `DRY_RUN=true` dostaniesz tylko potwierdzenie, bez publikacji.
3. Gdy wszystko działa, ustaw zmienną `DRY_RUN` na `false`.

Uwagi:
- Komendy przyjmowane są **tylko od właściciela repozytorium**. Komentarze innych osób są ignorowane.
- Stan (baza postów i zaszyfrowany token X) leży na gałęzi `promo-state`. Nie usuwaj jej.
  Jeśli zmienisz `STATE_KEY`, trzeba ponownie połączyć konto X.
- Repozytorium jest publiczne, więc **propozycje postów są widoczne publicznie**, zanim wyjdą na X.
  Jeśli to przeszkadza, przenieś `promo_x/` i workflow do prywatnego repozytorium.
- GitHub uruchamia zaplanowane akcje z opóźnieniem do kilkunastu minut i tylko z gałęzi domyślnej.

### Niezawodny zegar: cron-job.org

GitHub często pomija zaplanowane uruchomienia (przy dużym obciążeniu nawet godzinami).
Dlatego głównym zegarem jest darmowa usługa **cron-job.org**, która wywołuje akcję przez API GitHuba.

1. **Token GitHuba:** github.com → zdjęcie profilu → **Settings → Developer settings →
   Personal access tokens → Fine-grained tokens → Generate new token**.
   - Repository access: **Only select repositories → Tommytv**
   - Permissions → Repository → **Actions: Read and write** (nic więcej)
   - Expiration: najdłuższy możliwy okres. Ustaw przypomnienie w kalendarzu.
2. **cron-job.org:** załóż konto i dodaj 3 zadania (**Create cronjob**) z tymi samymi ustawieniami:
   - URL: `https://api.github.com/repos/giloo33/Tommytv/actions/workflows/promo-x.yml/dispatches`
   - zakładka *Advanced*: Request method **POST**, nagłówki:
     `Authorization: Bearer <token>`, `Accept: application/vnd.github+json`,
     `Content-Type: application/json`
   - Request body (różni się tylko `akcja`):

| Zadanie | Harmonogram (strefa Europe/Warsaw) | Request body |
|---|---|---|
| Publikacja | co 15 minut | `{"ref":"claude/funny-dijkstra-121nwp","inputs":{"akcja":"publikuj"}}` |
| Propozycje | codziennie 8:10 | `{"ref":"claude/funny-dijkstra-121nwp","inputs":{"akcja":"propozycje-auto"}}` |
| Statystyki | codziennie 21:45 | `{"ref":"claude/funny-dijkstra-121nwp","inputs":{"akcja":"statystyki"}}` |

Poprawna odpowiedź GitHuba to **204** albo **200**. `propozycje-auto` nie tworzy drugiej paczki,
jeśli tego dnia propozycje już powstały (np. z harmonogramu GitHuba). Token pozwala tylko
uruchamiać akcje w tym repozytorium.

## Zabezpieczenia

- Nic nie wychodzi bez Twojej akceptacji.
- Limit postów na dobę (`MAX_POSTS_PER_DAY`, domyślnie 3) i minimalny odstęp (`MIN_GAP_MINUTES`).
- Automatyczne odrzucanie postów za długich (>280 wg zasad X) i prawie-duplikatów.
- Prompt zabrania dopinania trendów „na siłę” (regulamin X) oraz nawiązań do tragedii i polityki.

## Ograniczenia / do zrobienia

- **Koszt X API:** publikacja działa na najtańszym dostępie, ale trendy z X i statystyki
  wymagają płatnego planu. Bez niego działa Google Trends + `topics.txt`, a `stats` zgłosi błąd.
  Sprawdź aktualny cennik na developer.x.com.
- Obrazki: dołącz zdjęcie (JPG/PNG/GIF/WEBP, do 5 MB) w komentarzu pod propozycją, także razem z `ok`.
  `bez obrazka` usuwa obrazek. Filmy wymagają uploadu kawałkami, czyli kolejnego kroku.
- Długość posta liczona jest w przybliżeniu (linki = 23 znaki, emoji = 2).
- Adres RSS Google Trends i endpointy X mogą się zmienić. Wtedy źródło zgłosi ostrzeżenie, a reszta działa dalej.

## Testy

```bash
pip install pytest && python -m pytest -q
```
