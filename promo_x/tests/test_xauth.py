import time
from types import SimpleNamespace
from urllib.parse import parse_qs, urlparse

import pytest

from tommypromo.xauth import SCOPES, TokenStore, XAuthError, build_authorize_url, parse_redirect


def test_authorize_url_has_pkce_and_scopes():
    url, state, verifier = build_authorize_url("cid", "http://localhost:8080/callback")
    q = parse_qs(urlparse(url).query)
    assert q["client_id"] == ["cid"] and q["state"] == [state]
    assert q["code_challenge_method"] == ["S256"] and len(verifier) >= 43
    assert set(q["scope"][0].split()) == set(SCOPES)


def test_parse_redirect_checks_state():
    assert parse_redirect("http://localhost:8080/callback?state=abc&code=XYZ", "abc") == "XYZ"
    with pytest.raises(XAuthError):
        parse_redirect("http://localhost:8080/callback?state=zle&code=XYZ", "abc")
    with pytest.raises(XAuthError):
        parse_redirect("http://localhost:8080/callback?error=access_denied&state=abc", "abc")


class FakeHttp:
    def __init__(self):
        self.calls = []

    def post(self, url, data, auth, timeout, headers):
        self.calls.append((data, auth))
        n = len(self.calls)
        body = {"access_token": f"AT{n}", "refresh_token": f"RT{n}", "expires_in": 7200}
        return SimpleNamespace(status_code=200, json=lambda: body, text="")


def test_token_refresh_rotates_and_saves(tmp_path):
    http = FakeHttp()
    store = TokenStore(tmp_path / "t.json", "cid", "secret", session=http)
    store.exchange_code("CODE", "http://localhost:8080/callback", "v" * 50)
    assert store.access_token() == "AT1"          # jeszcze wazny - bez odswiezania
    assert len(http.calls) == 1

    tok = store.load(); tok["expires_at"] = time.time() - 1; store.save(tok)
    assert store.access_token() == "AT2"          # wygasl -> refresh
    data, auth = http.calls[-1]
    assert data == {"grant_type": "refresh_token", "refresh_token": "RT1"} and auth == ("cid", "secret")
    assert store.load()["refresh_token"] == "RT2"  # nowy refresh token zapisany


def test_missing_token_gives_hint(tmp_path):
    with pytest.raises(XAuthError, match="auth"):
        TokenStore(tmp_path / "none.json", "cid", "").access_token()
