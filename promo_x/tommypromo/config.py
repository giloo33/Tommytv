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
    x_api_key: str
    x_api_secret: str
    x_access_token: str
    x_access_token_secret: str
    x_bearer_token: str
    dry_run: bool
    max_posts_per_day: int
    min_gap_minutes: int
    proposals_per_run: int
    trends_geo: str
    x_trends_woeid: int
    tz: ZoneInfo
    db_path: Path
    profile_path: Path
    topics_path: Path

    @property
    def has_x_write(self) -> bool:
        return all([self.x_api_key, self.x_api_secret, self.x_access_token, self.x_access_token_secret])


def load_config() -> Config:
    load_dotenv(PROJECT_DIR / ".env")
    env = os.environ.get
    return Config(
        x_api_key=env("X_API_KEY", ""),
        x_api_secret=env("X_API_SECRET", ""),
        x_access_token=env("X_ACCESS_TOKEN", ""),
        x_access_token_secret=env("X_ACCESS_TOKEN_SECRET", ""),
        x_bearer_token=env("X_BEARER_TOKEN", ""),
        dry_run=_bool(env("DRY_RUN"), True),
        max_posts_per_day=int(env("MAX_POSTS_PER_DAY", "3")),
        min_gap_minutes=int(env("MIN_GAP_MINUTES", "180")),
        proposals_per_run=int(env("PROPOSALS_PER_RUN", "5")),
        trends_geo=env("TRENDS_GEO", "PL"),
        x_trends_woeid=int(env("X_TRENDS_WOEID", "23424923")),
        tz=ZoneInfo(env("TIMEZONE", "Europe/Warsaw")),
        db_path=PROJECT_DIR / "data" / "promo.db",
        profile_path=PROJECT_DIR / "game_profile.md",
        topics_path=PROJECT_DIR / "topics.txt",
    )
