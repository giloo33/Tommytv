from dataclasses import replace
from datetime import datetime, timedelta, timezone
from types import SimpleNamespace

import pytest

from tommypromo.cli import next_occurrence
from tommypromo.config import load_config
from tommypromo.generator import Proposal, filter_proposals, generate
from tommypromo.publisher import can_publish_now, publish_due
from tommypromo.store import Store
from tommypromo.textutil import fits_x, too_similar, x_length
from tommypromo.trends import parse_google_trends_rss


@pytest.fixture
def cfg(monkeypatch):
    monkeypatch.setenv("DRY_RUN", "true")
    return replace(load_config(), max_posts_per_day=2, min_gap_minutes=60)


@pytest.fixture
def store():
    return Store(":memory:")


def test_x_length_counts_links_as_23():
    assert x_length("Zagraj! https://play.google.com/store/apps/details?id=x.y.z") == len("Zagraj! ") + 23
    assert x_length("zażółć") == 6
    assert not fits_x("a" * 281) and fits_x("a" * 280)


def test_too_similar():
    assert too_similar("Izzy chce kreatyny!", ["izzy chce kreatyny"])
    assert not too_similar("Nowa arena ZOMO", ["Izzy chce kreatyny"])


def test_parse_google_trends_rss():
    xml = """<?xml version="1.0"?><rss xmlns:ht="https://trends.google.com/trending/rss"><channel>
      <item><title>mecz polska</title><ht:approx_traffic>50000+</ht:approx_traffic>
        <ht:news_item><ht:news_item_title>Wynik meczu</ht:news_item_title></ht:news_item></item>
      <item><title>pogoda</title></item></channel></rss>"""
    assert parse_google_trends_rss(xml) == [("mecz polska", "ruch 50000+ | Wynik meczu"), ("pogoda", "")]


def test_filter_proposals_drops_long_and_duplicates():
    props = [Proposal("Nowy bohater!", None, "", "18:00", ""),
             Proposal("Nowy bohater!!", None, "", "18:00", ""),
             Proposal("x" * 300, None, "", "18:00", "")]
    kept, rejected = filter_proposals(props, [])
    assert [p.text for p in kept] == ["Nowy bohater!"]
    assert len(rejected) == 2


def test_next_occurrence_rolls_to_tomorrow(cfg):
    now = datetime(2026, 12, 17, 20, 0, tzinfo=cfg.tz)
    assert next_occurrence("21:30", cfg, now).day == 17
    assert next_occurrence("09:00", cfg, now).day == 18


def test_publish_respects_dry_run_and_limits(cfg, store):
    now = datetime.now(timezone.utc)
    for i in range(3):
        pid = store.add_proposal(f"post {i}", None, "", "", "10:00")
        store.approve(pid, f"post {i}", now - timedelta(minutes=1), None)

    events = publish_due(store, cfg, now)
    assert all(e.startswith("[DRY_RUN]") for e in events) and len(events) == 3
    assert store.published_since(now - timedelta(days=1)) == []

    store.mark_published(1, "111")
    ok, reason = can_publish_now(store, cfg, now)
    assert not ok and "odstep" in reason


def test_publish_real_path_uses_client(cfg, store):
    cfg = replace(cfg, dry_run=False, min_gap_minutes=0)
    now = datetime.now(timezone.utc)
    pid = store.add_proposal("hej", None, "", "", None)
    store.approve(pid, "hej", now - timedelta(minutes=1), None)
    client = SimpleNamespace(post=lambda text, media: "999", upload_image=None)
    events = publish_due(store, cfg, now, client=client)
    assert "999" in events[0]
    assert store.get(pid).status == "published"


def test_generate_parses_structured_output():
    payload = '{"proposals":[{"text":"Izzy wita!","trend":null,"why":"start","suggested_time":"18:00","media_hint":""}]}'
    response = SimpleNamespace(stop_reason="end_turn", content=[SimpleNamespace(type="text", text=payload)])
    calls = {}

    def create(**kwargs):
        calls.update(kwargs)
        return response

    client = SimpleNamespace(beta=SimpleNamespace(messages=SimpleNamespace(create=create)))
    out = generate("profil", [("google", "mecz", "")], [], 1, client=client)
    assert out[0].text == "Izzy wita!" and out[0].trend is None
    assert calls["model"] == "claude-opus-5-5"
    assert "mecz" in calls["messages"][0]["content"]


def test_daily_if_needed_skips_when_already_proposed(cfg, store):
    from tommypromo.cli import proposals_already_today
    assert not proposals_already_today(cfg, store)
    store.add_proposal("hej", None, "", "", None)
    assert proposals_already_today(cfg, store)
    tomorrow = datetime.now(timezone.utc) + timedelta(days=1)
    assert not proposals_already_today(cfg, store, now=tomorrow)
