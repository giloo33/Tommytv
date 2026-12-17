"""Zatwierdzanie postow przez zgloszenia (issues) na GitHubie - wygodne z iPada.

Kazda propozycja = jedno zgloszenie. Wlasciciel repozytorium odpisuje w komentarzu:
  ok            -> publikuj o proponowanej godzinie
  ok 18:30      -> publikuj o 18:30 (dzis lub jutro)
  ok teraz      -> publikuj od razu
  tekst: ...    -> zmien tresc (potem jeszcze "ok")
  nie           -> odrzuc
Komentarze innych osob sa ignorowane.
"""
from __future__ import annotations

import os
import re
from dataclasses import dataclass
from datetime import datetime

import requests

from .store import Post
from .textutil import X_LIMIT, fits_x, x_length

API = "https://api.github.com"
LABEL_PROPOSAL = "promo-propozycja"
LABEL_APPROVED = "promo-zatwierdzony"
LABEL_PUBLISHED = "promo-opublikowany"
LABEL_AUTH = "promo-polaczenie-x"
LABEL_COLORS = {LABEL_PROPOSAL: "fbca04", LABEL_APPROVED: "0e8a16",
                LABEL_PUBLISHED: "1d76db", LABEL_AUTH: "5319e7"}

HELP = """**Jak odpowiedziec** (komentarz pod tym zgloszeniem):
- `ok` - publikuj o proponowanej godzinie
- `ok 18:30` - publikuj o wybranej godzinie (dzis, a jesli juz minela - jutro)
- `ok teraz` - publikuj od razu
- `tekst: nowa tresc posta` - zmien tresc (potem napisz `ok`)
- `nie` - odrzuc"""


class GitHub:
    def __init__(self, repo: str | None = None, token: str | None = None, session=requests):
        self.repo = repo or os.environ["GITHUB_REPOSITORY"]
        self.http = session
        self.headers = {
            "Authorization": f"Bearer {token or os.environ['GITHUB_TOKEN']}",
            "Accept": "application/vnd.github+json",
            "X-GitHub-Api-Version": "2022-11-28",
        }

    def _req(self, method: str, path: str, **kw) -> dict:
        resp = self.http.request(method, f"{API}/repos/{self.repo}{path}", headers=self.headers,
                                 timeout=30, **kw)
        if resp.status_code >= 400:
            raise RuntimeError(f"GitHub API {method} {path}: HTTP {resp.status_code} {resp.text[:300]}")
        return resp.json() if resp.content else {}

    def ensure_labels(self) -> None:
        for name, color in LABEL_COLORS.items():
            try:
                self._req("POST", "/labels", json={"name": name, "color": color})
            except RuntimeError:
                pass  # juz istnieje

    def create_issue(self, title: str, body: str, labels: list[str]) -> int:
        return self._req("POST", "/issues", json={"title": title, "body": body, "labels": labels})["number"]

    def comment(self, number: int, body: str) -> None:
        self._req("POST", f"/issues/{number}/comments", json={"body": body})

    def list_comments(self, number: int) -> list[dict]:
        resp = self.http.request("GET", f"{API}/repos/{self.repo}/issues/{number}/comments",
                                 headers=self.headers, params={"per_page": 100}, timeout=30)
        if resp.status_code >= 400:
            raise RuntimeError(f"GitHub API comments: HTTP {resp.status_code}")
        return resp.json()

    def set_labels(self, number: int, labels: list[str]) -> None:
        self._req("PUT", f"/issues/{number}/labels", json={"labels": labels})

    def close(self, number: int, reason: str = "completed") -> None:
        self._req("PATCH", f"/issues/{number}", json={"state": "closed", "state_reason": reason})


def issue_title(post: Post) -> str:
    short = post.text.replace("\n", " ")
    return f"Post #{post.id}: {short[:60]}{'...' if len(short) > 60 else ''}"


def issue_body(post: Post) -> str:
    quoted = "\n".join(f"> {line}" for line in post.text.splitlines()) or ">"
    parts = [
        "### Proponowany post",
        quoted,
        f"\n`{x_length(post.text)}/{X_LIMIT}` znakow · proponowana godzina: **{post.suggested_time or '-'}**",
        f"\n**Trend:** {post.trend or '- (post niezalezny od trendow)'}",
        f"**Dlaczego:** {post.rationale}",
    ]
    if post.media_hint:
        parts.append(f"**Pasujaca grafika:** {post.media_hint} _(obrazki - wkrotce)_")
    parts += ["", "---", HELP]
    return "\n".join(parts)


@dataclass
class Command:
    kind: str           # ok | text | reject | unknown
    time: str | None = None   # "HH:MM", "now" albo None (= proponowana)
    text: str | None = None


TIME_RE = re.compile(r"^(\d{1,2})[:.](\d{2})$")


def parse_command(body: str) -> Command:
    stripped = body.strip()
    first = stripped.splitlines()[0].strip().lower() if stripped else ""
    if first.startswith("tekst:"):
        return Command("text", text=stripped.split(":", 1)[1].strip())
    words = first.split()
    if not words:
        return Command("unknown")
    if words[0] in ("ok", "tak", "zatwierdz", "zatwierdzam"):
        if len(words) == 1:
            return Command("ok")
        arg = words[1]
        if arg in ("teraz", "now"):
            return Command("ok", time="now")
        m = TIME_RE.match(arg)
        if m and int(m[1]) < 24 and int(m[2]) < 60:
            return Command("ok", time=f"{int(m[1]):02d}:{m[2]}")
        return Command("unknown")
    if words[0] in ("nie", "odrzuc", "odrzucam", "no"):
        return Command("reject")
    return Command("unknown")


def validate_text(text: str) -> str | None:
    if not fits_x(text):
        return f"Tresc ma {x_length(text)} znakow, a limit X to {X_LIMIT}. Skroc ja i wyslij `tekst: ...` jeszcze raz."
    return None


def fmt_local(dt: datetime, tz) -> str:
    return dt.astimezone(tz).strftime("%d.%m %H:%M")
