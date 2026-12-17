"""Ustawienia wczytywane z pliku .env (lub zmiennych srodowiskowych)."""
from __future__ import annotations

import os
from dataclasses import dataclass
from pathlib import Path
from zoneinfo import ZoneInfo

from dotenv import load_dotenv

PROJECT_DIR = Path(__file__).resolve().parent.parent


def _bool(value: str | None, default: bool) -> bool:
    if value is None or value == "":
        return default
    return value.strip().lower() in ("1", "true", "yes", "tak")


@dataclass(frozen=True)
class Config:
    x_client_id: str
    x_client_secret: str
    x_redirect_uri: str
    x_bearer_token: str
    dry_run: bool
    max_posts_per_day: int
    min_gap_minutes: int
    proposals_per_run: int
    trends_geo: str
    x_trends_woeid: int
    tz: ZoneInfo
    db_path: Path
    token_path: Path
    state_key: str
    profile_path: Path
    topics_path: Path

    def fernet(self):
        if not self.state_key:
            return None
        from .xauth import fernet_from_passphrase
        return fernet_from_passphrase(self.state_key)

    def token_store(self):
        from .xauth import TokenStore
        return TokenStore(self.token_path, self.x_client_id, self.x_client_secret, fernet=self.fernet())

    @property
    def has_x_write(self) -> bool:
        return bool(self.x_client_id and self.x_redirect_uri)


def load_config() -> Config:
    load_dotenv(PROJECT_DIR / ".env")
    env = os.environ.get
    return Config(
        x_client_id=env("X_CLIENT_ID", ""),
        x_client_secret=env("X_CLIENT_SECRET", ""),
        x_redirect_uri=env("X_REDIRECT_URI", ""),
        x_bearer_token=env("X_BEARER_TOKEN", ""),
        dry_run=_bool(env("DRY_RUN"), True),
        max_posts_per_day=int(env("MAX_POSTS_PER_DAY", "3")),
        min_gap_minutes=int(env("MIN_GAP_MINUTES", "180")),
        proposals_per_run=int(env("PROPOSALS_PER_RUN", "5")),
        trends_geo=env("TRENDS_GEO", "PL"),
        x_trends_woeid=int(env("X_TRENDS_WOEID", "23424923")),
        tz=ZoneInfo(env("TIMEZONE", "Europe/Warsaw")),
        db_path=PROJECT_DIR / "data" / "promo.db",
        token_path=PROJECT_DIR / "data" / ("x_token.enc" if env("STATE_KEY") else "x_token.json"),
        state_key=env("STATE_KEY", ""),
        profile_path=PROJECT_DIR / "game_profile.md",
        topics_path=PROJECT_DIR / "topics.txt",
    )
