"""Zbieranie tematow dnia z kilku zrodel.

- Google Trends (RSS, za darmo, bez klucza)
- X API trends (tylko jesli plan API na to pozwala i jest X_BEARER_TOKEN)
- topics.txt - Twoja reczna lista (np. premiera, swieta, wydarzenia w branzy gier)
"""
from __future__ import annotations

import logging
import xml.etree.ElementTree as ET
from pathlib import Path

import requests

from .config import Config

log = logging.getLogger(__name__)
TIMEOUT = 20
GOOGLE_TRENDS_RSS = "https://trends.google.com/trending/rss?geo={geo}"
X_TRENDS_URL = "https://api.x.com/2/trends/by/woeid/{woeid}"


def _local(tag: str) -> str:
    return tag.rsplit("}", 1)[-1]


def parse_google_trends_rss(xml_text: str) -> list[tuple[str, str]]:
    """Zwraca [(temat, opis)]; opis = szacowany ruch + tytul newsa, jesli jest."""
    root = ET.fromstring(xml_text)
    out: list[tuple[str, str]] = []
    for item in root.iter("item"):
        title, traffic, news = "", "", ""
        for el in item.iter():
            name = _local(el.tag)
            if name == "title" and not title:
                title = (el.text or "").strip()
            elif name == "approx_traffic":
                traffic = (el.text or "").strip()
            elif name == "news_item_title" and not news:
                news = (el.text or "").strip()
        if title:
            detail = " | ".join(p for p in (f"ruch {traffic}" if traffic else "", news) if p)
            out.append((title, detail))
    return out


def fetch_google_trends(geo: str) -> list[tuple[str, str]]:
    resp = requests.get(GOOGLE_TRENDS_RSS.format(geo=geo), timeout=TIMEOUT,
                        headers={"User-Agent": "Mozilla/5.0 (trend-reader)"})
    resp.raise_for_status()
    return parse_google_trends_rss(resp.text)


def fetch_x_trends(cfg: Config) -> list[tuple[str, str]]:
    if not cfg.x_bearer_token:
        return []
    resp = requests.get(X_TRENDS_URL.format(woeid=cfg.x_trends_woeid), timeout=TIMEOUT,
                        headers={"Authorization": f"Bearer {cfg.x_bearer_token}"})
    if resp.status_code in (401, 403):
        log.warning("X trends niedostepne w Twoim planie API (HTTP %s) - pomijam.", resp.status_code)
        return []
    resp.raise_for_status()
    out = []
    for t in resp.json().get("data", []):
        count = t.get("tweet_count")
        out.append((t.get("trend_name", ""), f"{count} postow" if count else ""))
    return [x for x in out if x[0]]


def read_manual_topics(path: Path) -> list[tuple[str, str]]:
    if not path.exists():
        return []
    out = []
    for line in path.read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if line and not line.startswith("#"):
            name, _, detail = line.partition("|")
            out.append((name.strip(), detail.strip()))
    return out


def collect_all(cfg: Config) -> dict[str, list[tuple[str, str]]]:
    """Pobiera ze wszystkich zrodel; blad jednego zrodla nie zatrzymuje reszty."""
    results: dict[str, list[tuple[str, str]]] = {}
    sources = {
        "google": lambda: fetch_google_trends(cfg.trends_geo),
        "x": lambda: fetch_x_trends(cfg),
        "manual": lambda: read_manual_topics(cfg.topics_path),
    }
    for name, fn in sources.items():
        try:
            results[name] = fn()
        except Exception as exc:  # siec, zmiana formatu itp.
            log.warning("Zrodlo %s nie dziala: %s", name, exc)
            results[name] = []
    return results
