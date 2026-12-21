"""Pomocnicze: liczenie dlugosci posta tak jak X i wykrywanie powtorek."""
from __future__ import annotations

import re
import unicodedata
from difflib import SequenceMatcher

X_LIMIT = 280
URL_RE = re.compile(r"https?://\S+")
URL_WEIGHT = 23  # X liczy kazdy link jako 23 znaki (t.co)


def x_length(text: str) -> int:
    """Przyblizona dlugosc wg zasad X: linki = 23, znaki CJK/emoji = 2, reszta = 1."""
    length = 0
    rest = URL_RE.sub("", text)
    length += URL_WEIGHT * len(URL_RE.findall(text))
    for ch in unicodedata.normalize("NFC", rest):
        cp = ord(ch)
        light = (cp <= 0x10FF or 0x2000 <= cp <= 0x200D or 0x2010 <= cp <= 0x201F
                 or 0x2032 <= cp <= 0x2037)
        length += 1 if light else 2
    return length


def fits_x(text: str) -> bool:
    return 0 < x_length(text) <= X_LIMIT


def too_similar(text: str, others: list[str], threshold: float = 0.8) -> bool:
    """X karze za powtarzanie tych samych tresci - odrzucamy prawie-duplikaty."""
    a = text.lower()
    return any(SequenceMatcher(None, a, b.lower()).ratio() >= threshold for b in others)
