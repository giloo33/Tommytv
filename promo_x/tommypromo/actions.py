"""Logika uruchamiana w GitHub Actions (zgloszenia zamiast interaktywnego review)."""
from __future__ import annotations

import json
import os
from datetime import datetime
from pathlib import Path

from . import gh as ghmod
from .config import Config
from .publisher import publish_due
from .store import Store, utcnow
from .xauth import XAuthError, build_authorize_url, parse_redirect, read_secret_json, write_secret_json


def open_issues_for_new_proposals(store: Store, github: ghmod.GitHub) -> int:
    github.ensure_labels()
    n = 0
    for post in store.posts("pending", limit=200):
        if post.issue_number:
            continue
        number = github.create_issue(ghmod.issue_title(post), ghmod.issue_body(post), [ghmod.LABEL_PROPOSAL])
        store.set_issue(post.id, number)
        n += 1
    return n


def issue_notifier(github: ghmod.GitHub, cfg: Config):
    def notify(post, tweet_id, error):
        if not post.issue_number:
            return
        if tweet_id:
            github.comment(post.issue_number, f"Opublikowane: https://x.com/i/status/{tweet_id}")
            if post.media_path and not Path(post.media_path).is_absolute():
                (cfg.db_path.parent / post.media_path).unlink(missing_ok=True)
            github.set_labels(post.issue_number, [ghmod.LABEL_PUBLISHED])
            github.close(post.issue_number)
        else:
            github.comment(post.issue_number, f"Nie udalo sie opublikowac:\n```\n{error}\n```\n"
                                              "Popraw i odpisz `ok`, aby sprobowac ponownie.")
    return notify


def publish_with_issues(store: Store, cfg: Config, github: ghmod.GitHub, now: datetime | None = None) -> list[str]:
    return publish_due(store, cfg, now or utcnow(), notify=issue_notifier(github, cfg))


# --- polaczenie konta X (OAuth 2.0) przez zgloszenie ---

def auth_pending_path(cfg: Config):
    return cfg.token_path.parent / "auth_pending.enc"


def start_auth(cfg: Config, github: ghmod.GitHub, owner: str | None = None, wait_seconds: int = 0,
               poll_seconds: float = 2.0, sleep=None, clock=None) -> int:
    """Tworzy zgloszenie z linkiem i (gdy wait_seconds > 0) czeka na komentarz z adresem.

    X daje tylko 30 s na wymiane kodu, a start akcji GitHuba po komentarzu trwa dluzej -
    dlatego ta sama akcja czeka i sprawdza komentarze co kilka sekund.
    """
    import time as _time
    sleep = sleep or _time.sleep
    clock = clock or _time.monotonic
    if not cfg.state_key:
        raise XAuthError("Brak sekretu STATE_KEY - bez niego token nie bylby zaszyfrowany.")
    old = read_secret_json(auth_pending_path(cfg), cfg.fernet()) if auth_pending_path(cfg).exists() else None
    url, state, verifier = build_authorize_url(cfg.x_client_id, cfg.x_redirect_uri)
    github.ensure_labels()
    minutes = max(1, wait_seconds // 60)
    number = github.create_issue(
        "Polacz konto X z programem",
        f"**Program czeka na Ciebie {minutes} min.** X daje tylko **30 sekund** od klikniecia "
        "Authorize do wklejenia adresu - przygotuj sie i dzialaj szybko.\n\n"
        "1. Przytrzymaj palec na linku ponizej i wybierz **Otworz w nowej karcie**:\n\n"
        f"   [Polacz z X]({url})\n\n"
        "2. W nowej karcie kliknij **Authorize app** (jako konto gry). Strona `localhost` sie nie "
        "zaladuje - to normalne.\n"
        "3. Od razu skopiuj **caly adres z paska**, wroc do tej karty, wklej go jako komentarz "
        "i kliknij **Comment**.\n\n"
        "Nie zdazyles? Po prostu kliknij link jeszcze raz i powtorz (dopoki program czeka).",
        [ghmod.LABEL_AUTH],
    )
    write_secret_json(auth_pending_path(cfg), {"state": state, "verifier": verifier, "issue": number}, cfg.fernet())
    if old and old.get("issue") and old["issue"] != number:
        try:
            github.comment(old["issue"], f"Nieaktualne - zobacz #{number}.")
            github.close(old["issue"], "not_planned")
        except RuntimeError:
            pass
    if wait_seconds > 0:
        wait_for_auth_comment(cfg, github, number, owner, wait_seconds, poll_seconds, sleep, clock)
    return number


def wait_for_auth_comment(cfg, github, number, owner, wait_seconds, poll_seconds, sleep, clock) -> bool:
    seen: set[int] = set()
    deadline = clock() + wait_seconds
    while clock() < deadline:
        for c in github.list_comments(number):
            if c["id"] in seen:
                continue
            seen.add(c["id"])
            if owner and c["user"]["login"] != owner:
                continue
            body = (c.get("body") or "").strip()
            if "code=" not in body:
                continue
            msg = finish_auth(cfg, github, number, body.split()[0], retry_hint=True)
            github.comment(number, msg)
            if msg.startswith("Polaczono"):
                return True
        sleep(poll_seconds)
    github.comment(number, "Czas minal. Uruchom ponownie akcje **Promocja na X -> polacz-z-x**.")
    github.close(number, "not_planned")
    auth_pending_path(cfg).unlink(missing_ok=True)
    return False


def finish_auth(cfg: Config, github: ghmod.GitHub, issue_number: int, comment: str,
                retry_hint: bool = False) -> str:
    pending = read_secret_json(auth_pending_path(cfg), cfg.fernet())
    if not pending or pending.get("issue") != issue_number:
        return ""  # juz obsluzone (np. przez czekajaca akcje) albo nieaktualne
    try:
        code = parse_redirect(comment, pending["state"])
        cfg.token_store().exchange_code(code, cfg.x_redirect_uri, pending["verifier"])
    except XAuthError as exc:
        hint = ("Kliknij link jeszcze raz i wklej nowy adres szybciej (limit X: 30 s)."
                if retry_hint else "Uruchom ponownie akcje **polacz-z-x**.")
        return f"Nie udalo sie: {exc}\n\n{hint}"
    auth_pending_path(cfg).unlink(missing_ok=True)
    github.close(issue_number)
    return "Polaczono z kontem X. Token jest zaszyfrowany i bedzie odswiezany automatycznie."


# --- komentarze ---

def handle_comment_event(event: dict, store: Store, cfg: Config, github: ghmod.GitHub) -> str:
    """Obsluguje komentarz pod zgloszeniem. Zwraca opis tego, co zrobiono (do logu)."""
    issue = event["issue"]
    number = issue["number"]
    author = event["comment"]["user"]["login"]
    owner = event["repository"]["owner"]["login"]
    body = event["comment"]["body"] or ""
    labels = {lbl["name"] for lbl in issue.get("labels", [])}

    if author != owner:
        return f"ignoruje komentarz od {author} (nie wlasciciel)"

    if ghmod.LABEL_AUTH in labels:
        if "code=" not in body:
            return "brak kodu w komentarzu"
        # Zwykle obsluguje to czekajaca akcja polacz-z-x; tu tylko gdy jeszcze nikt tego nie zrobil.
        msg = finish_auth(cfg, github, number, body.strip().split()[0])
        if msg:
            github.comment(number, msg)
        return msg or "polaczenie juz obsluzone"

    post = store.by_issue(number)
    if not post:
        return "to zgloszenie nie jest propozycja posta"
    if post.status == "published":
        github.comment(number, "Ten post jest juz opublikowany.")
        return "juz opublikowany"

    images, rest = ghmod.extract_images(body)
    cmd = ghmod.parse_command(rest)
    notes = []
    if images:
        try:
            rel = download_image(images[0], cfg, post.id)
            store.set_media(post.id, rel)
            post = store.get(post.id)
            notes.append("Obrazek dodany - pojdzie razem z postem.")
        except Exception as exc:
            github.comment(number, f"Nie udalo sie pobrac obrazka: {exc}\n\nWyslij JPG/PNG do 5 MB.")
            return f"#{post.id} blad obrazka"
    if cmd.kind == "no_image":
        store.set_media(post.id, None)
        github.comment(number, "Obrazek usuniety - post pojdzie bez niego.")
        return f"#{post.id} bez obrazka"
    if cmd.kind == "none":
        if notes:
            github.comment(number, notes[0] + " Napisz `ok` (albo `ok 18:30`), aby zatwierdzic.")
            return f"#{post.id} obrazek"
        cmd = ghmod.Command("unknown")
    if cmd.kind == "unknown":
        github.comment(number, "Nie rozumiem tej komendy.\n\n" + ghmod.HELP)
        return "nieznana komenda"

    if cmd.kind == "reject":
        store.set_status(post.id, "rejected")
        github.comment(number, "Odrzucony.")
        github.close(number, "not_planned")
        return f"#{post.id} odrzucony"

    if cmd.kind == "text":
        err = ghmod.validate_text(cmd.text or "")
        if err:
            github.comment(number, err)
            return "tekst za dlugi"
        store.update_text(post.id, cmd.text)
        if post.status in ("rejected", "failed"):
            store.set_status(post.id, "pending")
        github.comment(number, f"Nowa tresc zapisana ({len(cmd.text)} znakow). Napisz `ok`, aby zatwierdzic:\n\n> {cmd.text}")
        return f"#{post.id} nowa tresc"

    # ok
    from .cli import next_occurrence
    now = utcnow()
    when = now if cmd.time == "now" else next_occurrence(cmd.time or post.suggested_time, cfg, now)
    store.approve(post.id, post.text, when, post.media_path)
    github.set_labels(number, [ghmod.LABEL_APPROVED])
    extra = " (tryb probny DRY_RUN - nic nie zostanie naprawde wyslane)" if cfg.dry_run else ""
    pic = " z obrazkiem" if post.media_path else ""
    github.comment(number, " ".join(notes + [f"Zatwierdzony{pic} na **{ghmod.fmt_local(when, cfg.tz)}**{extra}."]))
    events = publish_with_issues(store, cfg, github, now)  # "teraz" lub zalegle - od razu
    return f"#{post.id} zatwierdzony; " + "; ".join(events)


IMAGE_EXT = {"image/jpeg": ".jpg", "image/png": ".png", "image/gif": ".gif", "image/webp": ".webp"}


def download_image(url: str, cfg: Config, post_id: int, session=None) -> str:
    """Pobiera obrazek dolaczony w komentarzu. Zwraca sciezke wzgledem katalogu data/."""
    import requests
    from .publisher import MAX_IMAGE_BYTES
    http = session or requests
    resp = http.get(url, timeout=60, allow_redirects=True)
    if resp.status_code in (401, 403, 404) and os.environ.get("GITHUB_TOKEN"):
        resp = http.get(url, timeout=60, allow_redirects=True,
                        headers={"Authorization": f"Bearer {os.environ['GITHUB_TOKEN']}"})
    if resp.status_code >= 400:
        raise RuntimeError(f"HTTP {resp.status_code}")
    mime = resp.headers.get("Content-Type", "").split(";")[0].strip().lower()
    if mime not in IMAGE_EXT:
        raise RuntimeError(f"to nie jest obsługiwany obrazek ({mime or 'nieznany typ'})")
    if len(resp.content) > MAX_IMAGE_BYTES:
        raise RuntimeError(f"za duzy ({len(resp.content) // 1024} KB, limit 5 MB)")
    rel = f"media/post_{post_id}{IMAGE_EXT[mime]}"
    target = cfg.db_path.parent / rel
    target.parent.mkdir(parents=True, exist_ok=True)
    for old in target.parent.glob(f"post_{post_id}.*"):
        old.unlink()
    target.write_bytes(resp.content)
    return rel


def load_event(path: str) -> dict:
    with open(path, encoding="utf-8") as fh:
        return json.load(fh)
