"""Wiersz polecen: python -m tommypromo <komenda>"""
from __future__ import annotations

import argparse
import logging
import sys
from datetime import datetime, time, timedelta
from pathlib import Path

from .config import Config, load_config
from .store import Store, utcnow
from .textutil import X_LIMIT, fits_x, x_length


def next_occurrence(hhmm: str | None, cfg: Config, now: datetime | None = None) -> datetime:
    """Najblizszy moment o podanej godzinie (dzis lub jutro) w strefie TIMEZONE."""
    now = (now or utcnow()).astimezone(cfg.tz)
    try:
        h, m = (int(x) for x in (hhmm or "").split(":"))
        target = datetime.combine(now.date(), time(h, m), tzinfo=cfg.tz)
    except ValueError:
        return now + timedelta(minutes=5)
    if target <= now:
        target += timedelta(days=1)
    return target


# --- komendy ---

def cmd_collect(cfg: Config, store: Store, args) -> int:
    from .trends import collect_all
    for source, items in collect_all(cfg).items():
        store.add_trends(source, items)
        print(f"{source:7} {len(items):3} tematow" + (f"  np. {', '.join(n for n, _ in items[:5])}" if items else ""))
    return 0


def cmd_propose(cfg: Config, store: Store, args) -> int:
    from .generator import filter_proposals, generate
    trends = [(r["source"], r["name"], r["detail"])
              for r in store.recent_trends(utcnow() - timedelta(hours=24))][:40]
    published = store.published_since(utcnow() - timedelta(days=30))
    history = [{"text": p.text, "trend": p.trend, "metrics": p.metrics} for p in published[-15:]]
    previous = [p.text for p in store.posts(limit=200)]
    profile = cfg.profile_path.read_text(encoding="utf-8")

    proposals = generate(profile, trends, history, args.count or cfg.proposals_per_run)
    kept, rejected = filter_proposals(proposals, previous)
    for p in kept:
        pid = store.add_proposal(p.text, p.trend, p.why, p.media_hint, p.suggested_time)
        print(f"+ #{pid} [{p.suggested_time}] {p.text}")
    for r in rejected:
        print(f"- odrzucony automatycznie: {r}")
    print(f"\n{len(kept)} nowych propozycji czeka na akceptacje: python -m tommypromo review")
    return 0


def _ask(prompt: str, default: str = "") -> str:
    ans = input(f"{prompt}" + (f" [{default}]" if default else "") + ": ").strip()
    return ans or default


def cmd_review(cfg: Config, store: Store, args) -> int:
    pending = store.posts("pending")
    if not pending:
        print("Brak propozycji do przejrzenia. Uruchom: python -m tommypromo propose")
        return 0
    for post in pending:
        print("\n" + "=" * 70)
        print(f"#{post.id}  ({x_length(post.text)}/{X_LIMIT} znakow)")
        print(post.text)
        print(f"  trend: {post.trend or '-'}   proponowana godzina: {post.suggested_time or '-'}")
        print(f"  dlaczego: {post.rationale}")
        if post.media_hint:
            print(f"  grafika: {post.media_hint}")
        choice = _ask("[a]kceptuj  [e]dytuj  [o]drzuc  [p]omin  [k]oniec", "p").lower()
        if choice.startswith("k"):
            break
        if choice.startswith("o"):
            store.set_status(post.id, "rejected")
            print("odrzucony")
            continue
        if not (choice.startswith("a") or choice.startswith("e")):
            continue
        text = post.text
        if choice.startswith("e"):
            text = _ask("Nowa tresc (Enter = bez zmian)", "") or post.text
            if not fits_x(text):
                print(f"Za dlugi ({x_length(text)} znakow) - pomijam, popraw przy nastepnym review.")
                continue
        when = _ask("Godzina publikacji HH:MM", post.suggested_time or "")
        media = _ask("Sciezka do obrazka (Enter = bez)", "") or None
        if media and not Path(media).is_file():
            print(f"Nie ma pliku {media} - publikuje bez obrazka.")
            media = None
        scheduled = next_occurrence(when, cfg)
        store.approve(post.id, text, scheduled, media)
        print(f"zatwierdzony na {scheduled:%Y-%m-%d %H:%M}")
    return 0


def cmd_list(cfg: Config, store: Store, args) -> int:
    for p in store.posts(args.status, limit=args.limit):
        when = p.scheduled_at.astimezone(cfg.tz).strftime("%m-%d %H:%M") if p.scheduled_at else "--"
        extra = f" err={p.error}" if p.error else (f" {p.metrics}" if p.metrics else "")
        print(f"#{p.id:<4} {p.status:9} {when}  {p.text[:70]!r}{extra}")
    return 0


def _github():
    import os
    if os.environ.get("GITHUB_ACTIONS") and os.environ.get("GITHUB_TOKEN"):
        from .gh import GitHub
        return GitHub()
    return None


def cmd_publish(cfg: Config, store: Store, args) -> int:
    from .publisher import publish_due
    github = _github()
    if github:
        from .actions import publish_with_issues
        events = publish_with_issues(store, cfg, github)
    else:
        events = publish_due(store, cfg, utcnow())
    print("\n".join(events) or "Nic do opublikowania w tej chwili.")
    return 0


def cmd_stats(cfg: Config, store: Store, args) -> int:
    from .publisher import refresh_metrics
    try:
        n = refresh_metrics(store, cfg, utcnow() - timedelta(days=14))
    except RuntimeError as exc:
        print(f"Nie udalo sie pobrac statystyk (moze plan API ich nie obejmuje): {exc}")
        return 1
    print(f"Zaktualizowano statystyki {n} postow.")
    return cmd_list(cfg, store, argparse.Namespace(status="published", limit=20))


def cmd_auth(cfg: Config, store: Store, args) -> int:
    from .xauth import build_authorize_url, parse_redirect
    if not cfg.has_x_write:
        print("Uzupelnij X_CLIENT_ID, X_CLIENT_SECRET i X_REDIRECT_URI w .env")
        return 1
    url, state, verifier = build_authorize_url(cfg.x_client_id, cfg.x_redirect_uri)
    print("1. Otworz ten link w przegladarce (zalogowany jako konto gry) i kliknij Authorize:\n")
    print(url)
    print("\n2. X przekieruje Cie na adres zaczynajacy sie od", cfg.x_redirect_uri)
    print("   Strona moze sie nie zaladowac - to normalne. Skopiuj CALY adres z paska.")
    redirected = input("\nWklej adres tutaj: ")
    code = parse_redirect(redirected, state)
    cfg.token_store().exchange_code(code, cfg.x_redirect_uri, verifier)
    print(f"Gotowe. Token zapisany w {cfg.token_path} (odswieza sie automatycznie).")
    return 0


def proposals_already_today(cfg: Config, store: Store, now: datetime | None = None) -> bool:
    local_now = (now or utcnow()).astimezone(cfg.tz)
    start = datetime.combine(local_now.date(), time(0, 0), tzinfo=cfg.tz)
    return any(p.created_at >= start for p in store.posts(limit=50))


def cmd_daily(cfg: Config, store: Store, args) -> int:
    if getattr(args, "if_needed", False) and proposals_already_today(cfg, store):
        print("Propozycje na dzis juz sa - pomijam (uruchomienie automatyczne).")
        return 0
    cmd_collect(cfg, store, args)
    rc = cmd_propose(cfg, store, args)
    github = _github()
    if github:
        from .actions import open_issues_for_new_proposals
        print(f"Utworzono {open_issues_for_new_proposals(store, github)} zgloszen z propozycjami.")
    return rc


def cmd_gh_comment(cfg: Config, store: Store, args) -> int:
    import os
    from .actions import handle_comment_event, load_event
    from .gh import GitHub
    print(handle_comment_event(load_event(os.environ["GITHUB_EVENT_PATH"]), store, cfg, GitHub()))
    return 0


def cmd_gh_auth_start(cfg: Config, store: Store, args) -> int:
    import os
    from .actions import start_auth
    from .gh import GitHub
    owner = os.environ.get("GITHUB_REPOSITORY_OWNER")
    wait = int(os.environ.get("AUTH_WAIT_SECONDS", "600"))
    print(f"Zgloszenie #{start_auth(cfg, GitHub(), owner=owner, wait_seconds=wait)} - koniec czekania.")
    return 0


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(prog="tommypromo", description="Promocja TommyTV na X")
    sub = parser.add_subparsers(dest="cmd", required=True)
    sub.add_parser("auth", help="jednorazowe polaczenie z kontem X (OAuth 2.0)")
    sub.add_parser("collect", help="pobierz tematy dnia")
    p = sub.add_parser("propose", help="wygeneruj propozycje postow (Claude)")
    p.add_argument("--count", type=int)
    sub.add_parser("review", help="przejrzyj i zatwierdz propozycje")
    p = sub.add_parser("list", help="pokaz posty")
    p.add_argument("--status", choices=["pending", "approved", "rejected", "published", "failed"])
    p.add_argument("--limit", type=int, default=30)
    sub.add_parser("publish", help="opublikuj zatwierdzone posty, ktorych czas minal")
    sub.add_parser("stats", help="pobierz statystyki opublikowanych postow")
    sub.add_parser("gh-comment", help="(GitHub Actions) obsluz komentarz pod zgloszeniem")
    sub.add_parser("gh-auth-start", help="(GitHub Actions) zgloszenie z linkiem do polaczenia X")
    p = sub.add_parser("daily", help="collect + propose (do crona, raz rano)")
    p.add_argument("--count", type=int)
    p.add_argument("--if-needed", action="store_true",
                   help="pomin, jesli dzis juz powstaly propozycje (dla automatow)")
    args = parser.parse_args(argv)

    logging.basicConfig(level=logging.INFO, format="%(levelname)s %(message)s")
    cfg = load_config()
    store = Store(cfg.db_path)
    handlers = {"auth": cmd_auth, "collect": cmd_collect, "propose": cmd_propose, "review": cmd_review,
                "list": cmd_list, "publish": cmd_publish, "stats": cmd_stats, "daily": cmd_daily,
                "gh-comment": cmd_gh_comment, "gh-auth-start": cmd_gh_auth_start}
    if cfg.dry_run and args.cmd == "publish":
        print("DRY_RUN=true - nic nie zostanie naprawde opublikowane.", file=sys.stderr)
    return handlers[args.cmd](cfg, store, args)
