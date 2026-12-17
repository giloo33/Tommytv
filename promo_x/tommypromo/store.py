"""Baza SQLite: zebrane trendy i kolejka postow (pending -> approved -> published)."""
from __future__ import annotations

import json
import sqlite3
from dataclasses import dataclass
from datetime import datetime, timezone
from pathlib import Path

SCHEMA = """
CREATE TABLE IF NOT EXISTS trends (
    id INTEGER PRIMARY KEY,
    source TEXT NOT NULL,
    name TEXT NOT NULL,
    detail TEXT NOT NULL DEFAULT '',
    collected_at TEXT NOT NULL
);
CREATE TABLE IF NOT EXISTS posts (
    id INTEGER PRIMARY KEY,
    text TEXT NOT NULL,
    trend TEXT,
    rationale TEXT NOT NULL DEFAULT '',
    media_hint TEXT NOT NULL DEFAULT '',
    media_path TEXT,
    suggested_time TEXT,
    status TEXT NOT NULL DEFAULT 'pending',
    scheduled_at TEXT,
    created_at TEXT NOT NULL,
    published_at TEXT,
    tweet_id TEXT,
    error TEXT,
    metrics TEXT,
    issue_number INTEGER
);
"""

STATUSES = ("pending", "approved", "rejected", "published", "failed")


def utcnow() -> datetime:
    return datetime.now(timezone.utc)


@dataclass
class Post:
    id: int
    text: str
    trend: str | None
    rationale: str
    media_hint: str
    media_path: str | None
    suggested_time: str | None
    status: str
    scheduled_at: datetime | None
    created_at: datetime
    published_at: datetime | None
    tweet_id: str | None
    error: str | None
    metrics: dict | None
    issue_number: int | None = None


def _dt(value: str | None) -> datetime | None:
    return datetime.fromisoformat(value) if value else None


def _row_to_post(row: sqlite3.Row) -> Post:
    return Post(
        id=row["id"], text=row["text"], trend=row["trend"], rationale=row["rationale"],
        media_hint=row["media_hint"], media_path=row["media_path"],
        suggested_time=row["suggested_time"], status=row["status"],
        scheduled_at=_dt(row["scheduled_at"]), created_at=_dt(row["created_at"]),
        published_at=_dt(row["published_at"]), tweet_id=row["tweet_id"], error=row["error"],
        metrics=json.loads(row["metrics"]) if row["metrics"] else None,
        issue_number=row["issue_number"],
    )


class Store:
    def __init__(self, path: Path | str):
        if str(path) != ":memory:":
            Path(path).parent.mkdir(parents=True, exist_ok=True)
        self.db = sqlite3.connect(str(path))
        self.db.row_factory = sqlite3.Row
        self.db.executescript(SCHEMA)
        cols = {r["name"] for r in self.db.execute("PRAGMA table_info(posts)")}
        if "issue_number" not in cols:  # starsze bazy
            self.db.execute("ALTER TABLE posts ADD COLUMN issue_number INTEGER")
            self.db.commit()

    # --- trendy ---
    def add_trends(self, source: str, items: list[tuple[str, str]]) -> int:
        now = utcnow().isoformat()
        self.db.executemany(
            "INSERT INTO trends (source, name, detail, collected_at) VALUES (?, ?, ?, ?)",
            [(source, name, detail, now) for name, detail in items],
        )
        self.db.commit()
        return len(items)

    def recent_trends(self, since: datetime) -> list[sqlite3.Row]:
        return self.db.execute(
            "SELECT source, name, detail FROM trends WHERE collected_at >= ? "
            "GROUP BY source, name ORDER BY MAX(id) DESC",
            (since.isoformat(),),
        ).fetchall()

    # --- posty ---
    def add_proposal(self, text: str, trend: str | None, rationale: str,
                     media_hint: str, suggested_time: str | None) -> int:
        cur = self.db.execute(
            "INSERT INTO posts (text, trend, rationale, media_hint, suggested_time, created_at) "
            "VALUES (?, ?, ?, ?, ?, ?)",
            (text, trend, rationale, media_hint, suggested_time, utcnow().isoformat()),
        )
        self.db.commit()
        return cur.lastrowid

    def posts(self, status: str | None = None, limit: int = 100) -> list[Post]:
        if status:
            rows = self.db.execute(
                "SELECT * FROM posts WHERE status = ? ORDER BY COALESCE(scheduled_at, created_at) LIMIT ?",
                (status, limit),
            )
        else:
            rows = self.db.execute("SELECT * FROM posts ORDER BY id DESC LIMIT ?", (limit,))
        return [_row_to_post(r) for r in rows.fetchall()]

    def get(self, post_id: int) -> Post | None:
        row = self.db.execute("SELECT * FROM posts WHERE id = ?", (post_id,)).fetchone()
        return _row_to_post(row) if row else None

    def approve(self, post_id: int, text: str, scheduled_at: datetime, media_path: str | None) -> None:
        self.db.execute(
            "UPDATE posts SET status='approved', text=?, scheduled_at=?, media_path=? WHERE id=?",
            (text, scheduled_at.astimezone(timezone.utc).isoformat(), media_path, post_id),
        )
        self.db.commit()

    def set_status(self, post_id: int, status: str, error: str | None = None) -> None:
        assert status in STATUSES
        self.db.execute("UPDATE posts SET status=?, error=? WHERE id=?", (status, error, post_id))
        self.db.commit()

    def mark_published(self, post_id: int, tweet_id: str) -> None:
        self.db.execute(
            "UPDATE posts SET status='published', tweet_id=?, published_at=?, error=NULL WHERE id=?",
            (tweet_id, utcnow().isoformat(), post_id),
        )
        self.db.commit()

    def set_issue(self, post_id: int, issue_number: int) -> None:
        self.db.execute("UPDATE posts SET issue_number=? WHERE id=?", (issue_number, post_id))
        self.db.commit()

    def by_issue(self, issue_number: int) -> Post | None:
        row = self.db.execute("SELECT * FROM posts WHERE issue_number = ?", (issue_number,)).fetchone()
        return _row_to_post(row) if row else None

    def update_text(self, post_id: int, text: str) -> None:
        self.db.execute("UPDATE posts SET text=? WHERE id=?", (text, post_id))
        self.db.commit()

    def set_media(self, post_id: int, media_path: str | None) -> None:
        self.db.execute("UPDATE posts SET media_path=? WHERE id=?", (media_path, post_id))
        self.db.commit()

    def save_metrics(self, post_id: int, metrics: dict) -> None:
        self.db.execute("UPDATE posts SET metrics=? WHERE id=?", (json.dumps(metrics), post_id))
        self.db.commit()

    def published_since(self, since: datetime) -> list[Post]:
        rows = self.db.execute(
            "SELECT * FROM posts WHERE status='published' AND published_at >= ? ORDER BY published_at",
            (since.isoformat(),),
        ).fetchall()
        return [_row_to_post(r) for r in rows]

    def due_posts(self, now: datetime) -> list[Post]:
        rows = self.db.execute(
            "SELECT * FROM posts WHERE status='approved' AND scheduled_at <= ? ORDER BY scheduled_at",
            (now.astimezone(timezone.utc).isoformat(),),
        ).fetchall()
        return [_row_to_post(r) for r in rows]
