from dataclasses import replace
from datetime import timedelta

import pytest

from tommypromo import actions
from tommypromo.config import load_config
from tommypromo.gh import LABEL_APPROVED, LABEL_AUTH, LABEL_PUBLISHED, parse_command
from tommypromo.store import Store, utcnow
from tommypromo.xauth import read_secret_json


class FakeGitHub:
    def __init__(self):
        self.issues, self.comments, self.labels, self.closed = {}, [], {}, []

    def ensure_labels(self):
        pass

    def create_issue(self, title, body, labels):
        n = len(self.issues) + 1
        self.issues[n] = (title, body)
        self.labels[n] = labels
        return n

    def comment(self, n, body):
        self.comments.append((n, body))

    def set_labels(self, n, labels):
        self.labels[n] = labels

    def close(self, n, reason="completed"):
        self.closed.append((n, reason))


@pytest.fixture
def cfg(tmp_path, monkeypatch):
    monkeypatch.setenv("DRY_RUN", "true")
    c = load_config()
    return replace(c, token_path=tmp_path / "x_token.enc", state_key="tajne-haslo",
                   x_client_id="cid", x_redirect_uri="http://localhost:8080/callback",
                   min_gap_minutes=0)


def event(number, body, author="giloo33", labels=()):
    return {"issue": {"number": number, "labels": [{"name": l} for l in labels]},
            "comment": {"body": body, "user": {"login": author}},
            "repository": {"owner": {"login": "giloo33"}}}


def make_store_with_issue(gh):
    store = Store(":memory:")
    store.add_proposal("Izzy wraca na arene!", None, "bo tak", "", "18:00")
    assert actions.open_issues_for_new_proposals(store, gh) == 1
    assert actions.open_issues_for_new_proposals(store, gh) == 0  # bez duplikatow
    return store


@pytest.mark.parametrize("body,kind,time", [
    ("ok", "ok", None), ("OK 18:30", "ok", "18:30"), ("ok 9.05", "ok", "09:05"),
    ("ok teraz", "ok", "now"), ("nie", "reject", None), ("ok 25:00", "unknown", None),
    ("co to?", "unknown", None),
])
def test_parse_command(body, kind, time):
    cmd = parse_command(body)
    assert cmd.kind == kind and cmd.time == time


def test_text_command_keeps_case():
    assert parse_command("Tekst: Nowy POST\ndruga linia").text == "Nowy POST\ndruga linia"


def test_only_owner_can_approve(cfg):
    gh = FakeGitHub(); store = make_store_with_issue(gh)
    out = actions.handle_comment_event(event(1, "ok teraz", author="obcy"), store, cfg, gh)
    assert "ignoruje" in out and store.get(1).status == "pending" and not gh.comments


def test_ok_now_publishes_in_dry_run(cfg):
    gh = FakeGitHub(); store = make_store_with_issue(gh)
    out = actions.handle_comment_event(event(1, "ok teraz"), store, cfg, gh)
    assert store.get(1).status == "approved"
    assert gh.labels[1] == [LABEL_APPROVED] and "DRY_RUN" in out


def test_ok_now_real_publish_closes_issue(cfg, monkeypatch):
    cfg = replace(cfg, dry_run=False)
    gh = FakeGitHub(); store = make_store_with_issue(gh)

    class FakeX:
        def __init__(self, cfg): pass
        def post(self, text, media): return "123"
        def upload_image(self, p): raise AssertionError

    monkeypatch.setattr("tommypromo.publisher.XClient", FakeX)
    actions.handle_comment_event(event(1, "ok teraz"), store, cfg, gh)
    assert store.get(1).status == "published"
    assert gh.labels[1] == [LABEL_PUBLISHED] and (1, "completed") in gh.closed
    assert any("x.com/i/status/123" in c for _, c in gh.comments)


def test_text_then_reject(cfg):
    gh = FakeGitHub(); store = make_store_with_issue(gh)
    actions.handle_comment_event(event(1, "tekst: Krotsza wersja"), store, cfg, gh)
    assert store.get(1).text == "Krotsza wersja"
    actions.handle_comment_event(event(1, "tekst: " + "x" * 300), store, cfg, gh)
    assert store.get(1).text == "Krotsza wersja"
    actions.handle_comment_event(event(1, "nie"), store, cfg, gh)
    assert store.get(1).status == "rejected" and (1, "not_planned") in gh.closed


def test_auth_flow_encrypts_token(cfg, monkeypatch):
    gh = FakeGitHub(); store = Store(":memory:")
    number = actions.start_auth(cfg, gh)
    pending = read_secret_json(actions.auth_pending_path(cfg), cfg.fernet())
    assert b"verifier" not in actions.auth_pending_path(cfg).read_bytes()  # zaszyfrowane

    def fake_exchange(self, code, redirect, verifier):
        assert code == "KOD" and verifier == pending["verifier"]
        self.save({"access_token": "AT", "refresh_token": "RT", "expires_at": 9e12})

    monkeypatch.setattr("tommypromo.xauth.TokenStore.exchange_code", fake_exchange)
    url = f"http://localhost:8080/callback?state={pending['state']}&code=KOD"
    msg = actions.handle_comment_event(event(number, url, labels=[LABEL_AUTH]), store, cfg, gh)
    assert msg.startswith("Polaczono")
    assert cfg.token_store().access_token() == "AT"
    assert b"RT" not in cfg.token_path.read_bytes()
    assert not actions.auth_pending_path(cfg).exists()


class CommentingGitHub(FakeGitHub):
    """Udaje uzytkownika, ktory wkleja adres po kilku sprawdzeniach."""

    def __init__(self, cfg, author="giloo33", good=True):
        super().__init__()
        self.cfg, self.author, self.good, self.polls = cfg, author, good, 0

    def list_comments(self, n):
        self.polls += 1
        if self.polls < 3:
            return []
        pending = read_secret_json(actions.auth_pending_path(self.cfg), self.cfg.fernet())
        state = pending["state"] if pending and self.good else "zly"
        return [{"id": 1, "user": {"login": self.author},
                 "body": f"localhost:8080/callback?state={state}&code=KOD"}]


def fake_clock():
    t = [0.0]
    return (lambda s: t.__setitem__(0, t[0] + s)), (lambda: t[0])


def test_waiting_auth_exchanges_quickly(cfg, monkeypatch):
    calls = []
    monkeypatch.setattr("tommypromo.xauth.TokenStore.exchange_code",
                        lambda self, code, r, v: calls.append(code) or self.save(
                            {"access_token": "AT", "refresh_token": "RT", "expires_at": 9e12}))
    gh = CommentingGitHub(cfg)
    sleep, clock = fake_clock()
    n = actions.start_auth(cfg, gh, owner="giloo33", wait_seconds=60, sleep=sleep, clock=clock)
    assert calls == ["KOD"] and gh.polls == 3
    assert (n, "completed") in gh.closed and not actions.auth_pending_path(cfg).exists()
    # pozniejsza akcja od komentarza nie dopisuje mylacego komunikatu
    out = actions.handle_comment_event(event(n, "localhost:8080/callback?state=x&code=KOD", labels=[LABEL_AUTH]),
                                       Store(":memory:"), cfg, gh)
    assert out == "polaczenie juz obsluzone"


def test_waiting_auth_ignores_strangers_and_times_out(cfg):
    gh = CommentingGitHub(cfg, author="obcy")
    sleep, clock = fake_clock()
    n = actions.start_auth(cfg, gh, owner="giloo33", wait_seconds=10, sleep=sleep, clock=clock)
    assert (n, "not_planned") in gh.closed
    assert any("Czas minal" in c for _, c in gh.comments)
    assert not actions.auth_pending_path(cfg).exists()


def test_new_auth_closes_old_issue(cfg):
    gh = FakeGitHub()
    first = actions.start_auth(cfg, gh)
    second = actions.start_auth(cfg, gh)
    assert (first, "not_planned") in gh.closed and second != first


from types import SimpleNamespace as NS

from tommypromo import gh as ghmod
from tommypromo.publisher import XClient, media_id_from

PNG = b"\x89PNG\r\n\x1a\n" + b"0" * 100
IMG_URL = "https://github.com/user-attachments/assets/1234-abcd"


def test_extract_images_markdown_and_html():
    body = f"ok 18:30\n\n![IMG_1](  {IMG_URL})\n<img width=300 src=\"{IMG_URL}2\" alt=x>\n![x](https://evil.example/a.png)"
    body = body.replace("(  ", "(")
    urls, rest = ghmod.extract_images(body)
    assert urls == [IMG_URL, IMG_URL + "2"]
    assert ghmod.parse_command(rest).time == "18:30"
    assert ghmod.parse_command(ghmod.extract_images(f"![a]({IMG_URL})\nok")[1]).kind == "ok"


def fake_download(monkeypatch, content=PNG, ctype="image/png"):
    monkeypatch.setattr("requests.get", lambda url, **kw: NS(status_code=200, content=content,
                                                              headers={"Content-Type": ctype}))


def test_image_with_ok_attaches_and_approves(cfg, tmp_path, monkeypatch):
    cfg = replace(cfg, db_path=tmp_path / "promo.db")
    fake_download(monkeypatch)
    gh = FakeGitHub(); store = make_store_with_issue(gh)
    actions.handle_comment_event(event(1, f"![zdj]({IMG_URL})\nok 18:30"), store, cfg, gh)
    post = store.get(1)
    assert post.status == "approved" and post.media_path == "media/post_1.png"
    assert (tmp_path / "media" / "post_1.png").read_bytes() == PNG
    assert "z obrazkiem" in gh.comments[-1][1]


def test_image_only_then_remove(cfg, tmp_path, monkeypatch):
    cfg = replace(cfg, db_path=tmp_path / "promo.db")
    fake_download(monkeypatch)
    gh = FakeGitHub(); store = make_store_with_issue(gh)
    actions.handle_comment_event(event(1, f"![zdj]({IMG_URL})"), store, cfg, gh)
    assert store.get(1).status == "pending" and store.get(1).media_path
    actions.handle_comment_event(event(1, "bez obrazka"), store, cfg, gh)
    assert store.get(1).media_path is None


def test_bad_image_type_is_reported(cfg, tmp_path, monkeypatch):
    cfg = replace(cfg, db_path=tmp_path / "promo.db")
    fake_download(monkeypatch, ctype="image/heic")
    gh = FakeGitHub(); store = make_store_with_issue(gh)
    actions.handle_comment_event(event(1, f"![zdj]({IMG_URL}) ok"), store, cfg, gh)
    assert store.get(1).media_path is None and "obrazka" in gh.comments[-1][1]


def test_published_post_uploads_image_and_cleans_up(cfg, tmp_path, monkeypatch):
    cfg = replace(cfg, db_path=tmp_path / "promo.db", dry_run=False)
    fake_download(monkeypatch)
    uploaded = []

    class FakeX:
        def __init__(self, cfg): pass
        def upload_image(self, p): uploaded.append(p.read_bytes()); return "m1"
        def post(self, text, media): assert media == ["m1"]; return "777"

    monkeypatch.setattr("tommypromo.publisher.XClient", FakeX)
    gh = FakeGitHub(); store = make_store_with_issue(gh)
    actions.handle_comment_event(event(1, f"![zdj]({IMG_URL})\nok teraz"), store, cfg, gh)
    assert uploaded == [PNG] and store.get(1).status == "published"
    assert not (tmp_path / "media" / "post_1.png").exists()


def test_upload_falls_back_to_json(cfg, tmp_path, monkeypatch):
    img = tmp_path / "a.png"; img.write_bytes(PNG)
    calls = []

    def post(url, **kw):
        calls.append(kw)
        if "files" in kw:
            return NS(status_code=400, text="bad", json=lambda: {})
        return NS(status_code=200, text="", json=lambda: {"data": {"id": "999"}})

    monkeypatch.setattr("tommypromo.publisher.requests.post", post)
    client = XClient.__new__(XClient)
    client._headers = lambda: {}
    assert client.upload_image(img) == "999"
    assert calls[1]["json"]["media_type"] == "image/png"
    assert media_id_from({"media_id_string": "5"}) == "5"
