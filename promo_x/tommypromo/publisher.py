"""Publikacja na X przez oficjalne API v2 (OAuth 1.0a, kontekst uzytkownika)."""
from __future__ import annotations

import mimetypes
from datetime import datetime, timedelta
from pathlib import Path

import requests

from .config import Config
from .store import Post, Store

TWEETS_URL = "https://api.x.com/2/tweets"
MEDIA_UPLOAD_URL = "https://api.x.com/2/media/upload"
TIMEOUT = 60


class XClient:
    """Wywolania X API v2 w imieniu uzytkownika (OAuth 2.0 user context)."""

    def __init__(self, cfg: Config):
        if not cfg.has_x_write:
            raise RuntimeError("Brak X_CLIENT_ID / X_REDIRECT_URI w .env")
        self.tokens = cfg.token_store()

    def _headers(self) -> dict:
        return {"Authorization": f"Bearer {self.tokens.access_token()}"}

    def upload_image(self, path: Path) -> str:
        """Prosty upload obrazka (jpg/png/gif/webp). Wideo wymaga uploadu kawalkami - TODO."""
        mime = mimetypes.guess_type(path.name)[0] or "application/octet-stream"
        if not mime.startswith("image/"):
            raise ValueError(f"Na razie obslugiwane sa tylko obrazki, a nie {mime}")
        with path.open("rb") as fh:
            resp = requests.post(MEDIA_UPLOAD_URL, headers=self._headers(), timeout=TIMEOUT,
                                 files={"media": (path.name, fh, mime)},
                                 data={"media_category": "tweet_image"})
        _raise_for_x(resp)
        return resp.json()["data"]["id"]

    def post(self, text: str, media_ids: list[str] | None = None) -> str:
        body: dict = {"text": text}
        if media_ids:
            body["media"] = {"media_ids": media_ids}
        resp = requests.post(TWEETS_URL, headers=self._headers(), json=body, timeout=TIMEOUT)
        _raise_for_x(resp)
        return resp.json()["data"]["id"]

    def metrics(self, tweet_ids: list[str]) -> dict[str, dict]:
        """public_metrics (wyswietlenia, polubienia...). Wymaga planu API z odczytem."""
        resp = requests.get(TWEETS_URL, headers=self._headers(), timeout=TIMEOUT,
                            params={"ids": ",".join(tweet_ids), "tweet.fields": "public_metrics"})
        _raise_for_x(resp)
        return {t["id"]: t.get("public_metrics", {}) for t in resp.json().get("data", [])}


def _raise_for_x(resp: requests.Response) -> None:
    if resp.status_code >= 400:
        raise RuntimeError(f"X API HTTP {resp.status_code}: {resp.text[:500]}")


def can_publish_now(store: Store, cfg: Config, now: datetime) -> tuple[bool, str]:
    """Limity bezpieczenstwa: max postow na dobe i minimalny odstep."""
    day_ago = now - timedelta(hours=24)
    recent = store.published_since(day_ago)
    if len(recent) >= cfg.max_posts_per_day:
        return False, f"limit {cfg.max_posts_per_day} postow / 24 h osiagniety"
    if recent:
        last = max(p.published_at for p in recent)
        gap = now - last
        if gap < timedelta(minutes=cfg.min_gap_minutes):
            wait = timedelta(minutes=cfg.min_gap_minutes) - gap
            return False, f"za krotki odstep od ostatniego posta (poczekaj {int(wait.total_seconds() // 60)} min)"
    return True, ""


def publish_due(store: Store, cfg: Config, now: datetime, client: XClient | None = None,
                notify=None) -> list[str]:
    """Publikuje zatwierdzone posty, ktorych godzina juz minela. Zwraca log zdarzen."""
    log: list[str] = []
    for post in store.due_posts(now):
        ok, reason = can_publish_now(store, cfg, now)
        if not ok:
            log.append(f"#{post.id} czeka: {reason}")
            break
        if cfg.dry_run:
            log.append(f"[DRY_RUN] #{post.id} zostalby opublikowany: {post.text!r}"
                       + (f" + {post.media_path}" if post.media_path else ""))
            continue
        try:
            client = client or XClient(cfg)
            media_ids = [client.upload_image(Path(post.media_path))] if post.media_path else None
            tweet_id = client.post(post.text, media_ids)
            store.mark_published(post.id, tweet_id)
            log.append(f"#{post.id} opublikowany: https://x.com/i/status/{tweet_id}")
            if notify:
                notify(post, tweet_id, None)
        except Exception as exc:
            store.set_status(post.id, "failed", str(exc))
            log.append(f"#{post.id} BLAD: {exc}")
            if notify:
                notify(post, None, str(exc))
    return log


def refresh_metrics(store: Store, cfg: Config, since: datetime, client: XClient | None = None) -> int:
    posts: list[Post] = [p for p in store.published_since(since) if p.tweet_id]
    if not posts:
        return 0
    client = client or XClient(cfg)
    by_tweet = client.metrics([p.tweet_id for p in posts][:100])
    for p in posts:
        if p.tweet_id in by_tweet:
            store.save_metrics(p.id, by_tweet[p.tweet_id])
    return len(by_tweet)
