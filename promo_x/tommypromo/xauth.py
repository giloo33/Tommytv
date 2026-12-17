"""OAuth 2.0 (Authorization Code + PKCE) dla X - logowanie jako @HooliganNo1Game.

Nowe aplikacje X (od 1.12.2026) nie maja OAuth 1.0a, wiec publikujemy na OAuth 2.0.
Jednorazowo: `python -m tommypromo auth` -> otwierasz link, zatwierdzasz, wklejasz adres,
na ktory X Cie przekierowal. Potem tokeny odswiezaja sie same (scope offline.access).
"""
from __future__ import annotations

import base64
import hashlib
import json
import secrets
import time
from pathlib import Path
from urllib.parse import parse_qs, urlencode, urlparse

import requests

AUTHORIZE_URL = "https://x.com/i/oauth2/authorize"
TOKEN_URL = "https://api.x.com/2/oauth2/token"
SCOPES = ["tweet.read", "tweet.write", "users.read", "media.write", "offline.access"]
TIMEOUT = 30
REFRESH_MARGIN = 120  # odswiez, gdy do wygasniecia zostalo < 2 min


class XAuthError(RuntimeError):
    pass


def _pkce_pair() -> tuple[str, str]:
    verifier = secrets.token_urlsafe(64)[:96]
    challenge = base64.urlsafe_b64encode(hashlib.sha256(verifier.encode()).digest()).rstrip(b"=").decode()
    return verifier, challenge


def build_authorize_url(client_id: str, redirect_uri: str) -> tuple[str, str, str]:
    """Zwraca (url, state, code_verifier)."""
    verifier, challenge = _pkce_pair()
    state = secrets.token_urlsafe(16)
    params = {
        "response_type": "code",
        "client_id": client_id,
        "redirect_uri": redirect_uri,
        "scope": " ".join(SCOPES),
        "state": state,
        "code_challenge": challenge,
        "code_challenge_method": "S256",
    }
    return f"{AUTHORIZE_URL}?{urlencode(params)}", state, verifier


def parse_redirect(redirected_url: str, expected_state: str) -> str:
    query = parse_qs(urlparse(redirected_url.strip()).query)
    if "error" in query:
        raise XAuthError(f"X odmowil autoryzacji: {query['error'][0]}")
    if query.get("state", [""])[0] != expected_state:
        raise XAuthError("Niezgodny parametr state - zacznij logowanie od nowa.")
    code = query.get("code", [""])[0]
    if not code:
        raise XAuthError("W adresie nie ma parametru code=...")
    return code


class TokenStore:
    """Przechowuje tokeny w pliku JSON (data/x_token.json, poza gitem)."""

    def __init__(self, path: Path, client_id: str, client_secret: str, session=requests):
        self.path = path
        self.client_id = client_id
        self.client_secret = client_secret
        self.http = session

    def _token_request(self, data: dict) -> dict:
        auth = (self.client_id, self.client_secret) if self.client_secret else None
        if not auth:
            data = {**data, "client_id": self.client_id}
        resp = self.http.post(TOKEN_URL, data=data, auth=auth, timeout=TIMEOUT,
                              headers={"Content-Type": "application/x-www-form-urlencoded"})
        if resp.status_code >= 400:
            raise XAuthError(f"Blad tokenu X (HTTP {resp.status_code}): {resp.text[:300]}")
        tok = resp.json()
        tok["expires_at"] = time.time() + int(tok.get("expires_in", 7200))
        self.save(tok)
        return tok

    def exchange_code(self, code: str, redirect_uri: str, verifier: str) -> dict:
        return self._token_request({
            "grant_type": "authorization_code", "code": code,
            "redirect_uri": redirect_uri, "code_verifier": verifier,
        })

    def load(self) -> dict | None:
        if not self.path.exists():
            return None
        return json.loads(self.path.read_text(encoding="utf-8"))

    def save(self, tok: dict) -> None:
        self.path.parent.mkdir(parents=True, exist_ok=True)
        self.path.write_text(json.dumps(tok, indent=2), encoding="utf-8")
        try:
            self.path.chmod(0o600)
        except OSError:
            pass

    def access_token(self) -> str:
        tok = self.load()
        if not tok:
            raise XAuthError("Brak tokenu X. Uruchom najpierw: python -m tommypromo auth")
        if tok.get("expires_at", 0) - time.time() < REFRESH_MARGIN:
            if not tok.get("refresh_token"):
                raise XAuthError("Token wygasl i nie ma refresh_token. Uruchom: python -m tommypromo auth")
            # X rotuje refresh token - nowy zapisujemy od razu (w _token_request).
            tok = self._token_request({"grant_type": "refresh_token", "refresh_token": tok["refresh_token"]})
        return tok["access_token"]
