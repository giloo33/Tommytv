"""Logika uruchamiana w GitHub Actions (zgloszenia zamiast interaktywnego review)."""
from __future__ import annotations

import json
from datetime import datetime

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


def issue_notifier(github: ghmod.GitHub):
    def notify(post, tweet_id, error):
        if not post.issue_number:
            return
        if tweet_id:
            github.comment(post.issue_number, f"Opublikowane: https://x.com/i/status/{tweet_id}")
            github.set_labels(post.issue_number, [ghmod.LABEL_PUBLISHED])
            github.close(post.issue_number)
        else:
            github.comment(post.issue_number, f"Nie udalo sie opublikowac:\n```\n{error}\n```\n"
                                              "Popraw i odpisz `ok`, aby sprobowac ponownie.")
    return notify


def publish_with_issues(store: Store, cfg: Config, github: ghmod.GitHub, now: datetime | None = None) -> list[str]:
    return publish_due(store, cfg, now or utcnow(), notify=issue_notifier(github))


# --- polaczenie konta X (OAuth 2.0) przez zgloszenie ---

def auth_pending_path(cfg: Config):
    return cfg.token_path.parent / "auth_pending.enc"


def start_auth(cfg: Config, github: ghmod.GitHub) -> int:
    if not cfg.state_key:
        raise XAuthError("Brak sekretu STATE_KEY - bez niego token nie bylby zaszyfrowany.")
    url, state, verifier = build_authorize_url(cfg.x_client_id, cfg.x_redirect_uri)
    github.ensure_labels()
    number = github.create_issue(
        "Polacz konto X z programem",
        "1. Otworz link (bedac zalogowanym jako konto gry na X) i kliknij **Authorize app**:\n\n"
        f"   [Polacz z X]({url})\n\n"
        f"2. X przekieruje Cie na adres `{cfg.x_redirect_uri}?state=...&code=...`. "
        "Strona sie nie zaladuje - to normalne.\n"
        "3. Skopiuj **caly adres z paska** i wklej go jako komentarz pod tym zgloszeniem "
        "(w ciagu kilku minut - kod szybko wygasa).\n\n"
        "_Kod jest jednorazowy i bez sekretow programu nie da sie go uzyc._",
        [ghmod.LABEL_AUTH],
    )
    write_secret_json(auth_pending_path(cfg), {"state": state, "verifier": verifier, "issue": number}, cfg.fernet())
    return number


def finish_auth(cfg: Config, github: ghmod.GitHub, issue_number: int, comment: str) -> str:
    pending = read_secret_json(auth_pending_path(cfg), cfg.fernet())
    if not pending or pending.get("issue") != issue_number:
        return "To zgloszenie jest nieaktualne. Uruchom ponownie akcje **Polacz z X**."
    try:
        code = parse_redirect(comment, pending["state"])
        cfg.token_store().exchange_code(code, cfg.x_redirect_uri, pending["verifier"])
    except XAuthError as exc:
        return f"Nie udalo sie: {exc}\n\nUruchom ponownie akcje **Polacz z X**."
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
        msg = finish_auth(cfg, github, number, body.strip().split()[0] if body.strip() else body)
        github.comment(number, msg)
        return msg

    post = store.by_issue(number)
    if not post:
        return "to zgloszenie nie jest propozycja posta"
    if post.status == "published":
        github.comment(number, "Ten post jest juz opublikowany.")
        return "juz opublikowany"

    cmd = ghmod.parse_command(body)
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
    store.approve(post.id, post.text, when, None)
    github.set_labels(number, [ghmod.LABEL_APPROVED])
    extra = " (tryb probny DRY_RUN - nic nie zostanie naprawde wyslane)" if cfg.dry_run else ""
    github.comment(number, f"Zatwierdzony na **{ghmod.fmt_local(when, cfg.tz)}**{extra}.")
    events = publish_with_issues(store, cfg, github, now)  # "teraz" lub zalegle - od razu
    return f"#{post.id} zatwierdzony; " + "; ".join(events)


def load_event(path: str) -> dict:
    with open(path, encoding="utf-8") as fh:
        return json.load(fh)
