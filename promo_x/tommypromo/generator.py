"""Generowanie propozycji postow przez Claude na podstawie trendow i profilu gry."""
from __future__ import annotations

import json
from dataclasses import dataclass

import anthropic

from .textutil import X_LIMIT, fits_x, too_similar, x_length

MODEL = "claude-opus-5-5"

SYSTEM_PROMPT = f"""Jestes social media managerem malej, niezaleznej gry mobilnej.
Piszesz posty na X (dawny Twitter) promujace gre. Profil gry, jezyk postow, ton, hashtagi
i zakazy masz w profilu gry - traktuj je jako nadrzedne.

Zasady:
- Kazdy post ma max {X_LIMIT} znakow (link liczy sie jako 23). Pisz krocej, ok. 120-220 znakow.
- Nawiazuj do trendu TYLKO gdy da sie to zrobic naturalnie i z sensem dla gry. Regulamin X
  zabrania dopinania popularnych hashtagow do tresci, ktore ich nie dotycza - wtedy ustaw
  trend na null i napisz post "evergreen" (devlog, ciekawostka, pytanie, zart z bohaterem).
- Nigdy nie nawiazuj do tragedii, wypadkow, smierci, polityki, religii, prawdziwej przemocy.
- Hashtagi zgodnie z profilem gry. Bez spamu, bez powtarzania wczesniejszych postow.
- Rozne formaty w jednej paczce propozycji.
- Wykorzystaj wyniki wczesniejszych postow: rob wiecej tego, co mialo zaangazowanie.
- suggested_time: godzina publikacji HH:MM czasu polskiego (dopasowana do odbiorcow z profilu).
- media_hint: PO POLSKU, krotko, jaki zrzut ekranu / grafika z gry pasowalby do posta (lub pusty tekst).
- why: jedno zdanie PO POLSKU (dla autora), dlaczego ten post ma sens dzisiaj.
"""

SCHEMA = {
    "type": "object",
    "properties": {
        "proposals": {
            "type": "array",
            "items": {
                "type": "object",
                "properties": {
                    "text": {"type": "string"},
                    "trend": {"type": ["string", "null"]},
                    "why": {"type": "string"},
                    "suggested_time": {"type": "string"},
                    "media_hint": {"type": "string"},
                },
                "required": ["text", "trend", "why", "suggested_time", "media_hint"],
                "additionalProperties": False,
            },
        }
    },
    "required": ["proposals"],
    "additionalProperties": False,
}


@dataclass
class Proposal:
    text: str
    trend: str | None
    why: str
    suggested_time: str
    media_hint: str


class GenerationRefused(RuntimeError):
    pass


def build_user_prompt(profile: str, trends: list[tuple[str, str, str]],
                      history: list[dict], count: int) -> str:
    trend_lines = "\n".join(f"- [{src}] {name}" + (f" ({detail})" if detail else "")
                            for src, name, detail in trends) or "- (brak danych o trendach)"
    history_lines = "\n".join(
        f"- {h['text']!r} | trend: {h.get('trend') or '-'} | wyniki: {h.get('metrics') or 'brak danych'}"
        for h in history
    ) or "- (jeszcze nic nie opublikowano)"
    return (
        f"<profil_gry>\n{profile}\n</profil_gry>\n\n"
        f"<trendy_dzisiaj>\n{trend_lines}\n</trendy_dzisiaj>\n\n"
        f"<ostatnie_posty>\n{history_lines}\n</ostatnie_posty>\n\n"
        f"Przygotuj {count} roznych propozycji postow na dzis."
    )


def generate(profile: str, trends: list[tuple[str, str, str]], history: list[dict],
             count: int, client: anthropic.Anthropic | None = None) -> list[Proposal]:
    client = client or anthropic.Anthropic()
    response = client.beta.messages.create(
        model=MODEL,
        max_tokens=16000,
        betas=["server-side-fallback-2026-07-01"],
        fallbacks="default",
        output_config={"effort": "medium", "format": {"type": "json_schema", "schema": SCHEMA}},
        system=SYSTEM_PROMPT,
        messages=[{"role": "user", "content": build_user_prompt(profile, trends, history, count)}],
    )
    if response.stop_reason == "refusal":
        raise GenerationRefused("Model odmowil wygenerowania propozycji.")
    if response.stop_reason == "max_tokens":
        raise RuntimeError("Odpowiedz ucieta (max_tokens) - zmniejsz PROPOSALS_PER_RUN.")
    text = "".join(b.text for b in response.content if b.type == "text")
    data = json.loads(text)
    return [Proposal(**p) for p in data["proposals"]]


def filter_proposals(proposals: list[Proposal], previous_texts: list[str]) -> tuple[list[Proposal], list[str]]:
    """Odrzuca za dlugie i prawie-duplikaty. Zwraca (dobre, powody_odrzucen)."""
    kept: list[Proposal] = []
    rejected: list[str] = []
    seen = list(previous_texts)
    for p in proposals:
        if not fits_x(p.text):
            rejected.append(f"za dlugi ({x_length(p.text)} znakow): {p.text[:60]}...")
        elif too_similar(p.text, seen):
            rejected.append(f"zbyt podobny do wczesniejszego: {p.text[:60]}...")
        else:
            kept.append(p)
            seen.append(p.text)
    return kept, rejected
