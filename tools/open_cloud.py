# -*- coding: utf-8 -*-
"""Rozbiór odpowiedzi Open Cloud z narzędzia Studio `open_cloud_invoke` (wgrywanie dźwięku). Czyste funkcje, bez sieci."""
import json
import re

_NAGLOWEK = re.compile(r"^\s*[A-Z]{3,7}\s+\S+.*?->\s*(\d{3})\b", re.M)
_ID_OPERACJI = re.compile(r"^[A-Za-z0-9_.-]{1,200}$")
_ID_ZASOBU = re.compile(r"^\d{1,20}$")


def rozbierz_odpowiedz(tekst):
    """Tekst z open_cloud_invoke („METHOD url -> 200 OK\\n\\n{json}”) -> (kod HTTP albo 0, słownik albo None).

    Kod bierze się tylko z linii w tym formacie przed pierwszą pustą linią, treść — spod niej. None oznacza, że
    treści nie da się odczytać jako obiekt JSON (co NIE znaczy, że żądanie się nie udało)."""
    tekst = tekst or ""
    czesci = re.split(r"\r?\n\r?\n", tekst, maxsplit=1)
    m = _NAGLOWEK.search(czesci[0])
    kod = int(m.group(1)) if m else 0
    dane = None
    if len(czesci) == 2:
        try:
            dane = json.loads(czesci[1])
        except ValueError:
            dane = None
    if not isinstance(dane, dict):
        dane = None
    return kod, dane


def id_operacji(dane):
    """operationId z odpowiedzi na POST (albo ostatni człon „path”: operations/<id>); "" gdy brak/podejrzany."""
    if not isinstance(dane, dict):
        return ""
    op = str(dane.get("operationId") or "")
    if not op and isinstance(dane.get("path"), str) and dane["path"].startswith("operations/"):
        op = dane["path"].split("/")[-1]
    return op if _ID_OPERACJI.match(op) else ""


def moderacja_z_zasobu(zasob):
    """moderationResult.moderationState z obiektu zasobu (Open Cloud Assets v1) albo ""."""
    if not isinstance(zasob, dict):
        return ""
    mr = zasob.get("moderationResult")
    return str(mr.get("moderationState") or "") if isinstance(mr, dict) else ""


def id_zasobu(zasob):
    """assetId z obiektu zasobu (albo z „path”: assets/<id>); "" gdy brak albo nie są to same cyfry."""
    if not isinstance(zasob, dict):
        return ""
    asset = str(zasob.get("assetId") or "")
    if not asset and isinstance(zasob.get("path"), str) and zasob["path"].startswith("assets/"):
        asset = zasob["path"].split("/")[-1]
    return asset if _ID_ZASOBU.match(asset) else ""


def wynik_operacji(dane):
    """Odpowiedź GET /assets/v1/operations/<id> -> {gotowe, asset, moderacja, blad}."""
    if not isinstance(dane, dict):
        return {"gotowe": False, "asset": "", "moderacja": "", "blad": None}
    odp = dane.get("response") if isinstance(dane.get("response"), dict) else {}
    return {"gotowe": bool(dane.get("done")), "asset": id_zasobu(odp), "moderacja": moderacja_z_zasobu(odp),
            "blad": dane.get("error")}


def _folder_niezatwierdzony(tekst):
    t = str(tekst or "").lower()
    # druga treść: Studio od grudnia 2026 („… is not a file or inside a directory shared with the Assistant …”)
    return ("approved" in t and "director" in t) or "directory shared with the assistant" in t


def ocen_wyslanie(kod, dane, tekst, wyjatek=None, blad=False):
    """Co wiadomo po POST /assets/v1/assets -> (etap, operacja, opis).

    etap: „operacja” (jest numer operacji — czyli plik na pewno dotarł, nawet gdy kodu HTTP nie da się odczytać),
    „nie_wyslano” (Studio odmówiło przed wysłaniem — folder niezatwierdzony; rozpoznawane TYLKO przy błędzie bez kodu
    HTTP, wyjątku MCP albo 4xx, nigdy przy 2xx), „odrzucone_zadanie” (Open Cloud odpowiedział 4xx — zasób nie powstał),
    „nieznane” (wywołanie przerwane, odpowiedź nieczytelna, 5xx albo 2xx bez numeru operacji — NIE WIADOMO, czy zasób
    powstał). blad: znacznik is_error z wyniku narzędzia."""
    if wyjatek is not None:
        if _folder_niezatwierdzony(wyjatek):
            return "nie_wyslano", "", "folder nie jest zatwierdzony do wgrywania (błąd MCP: %s)" % wyjatek
        return "nieznane", "", "wywołanie przerwane: %s" % wyjatek
    tekst = tekst or ""
    op = id_operacji(dane)
    if op:
        return "operacja", op, "" if kod in (200, 201) else "numer operacji jest, kod HTTP %s" % (kod or "nieczytelny")
    if ((not kod and blad) or 400 <= kod < 500) and _folder_niezatwierdzony(tekst):
        return "nie_wyslano", "", "folder nie jest zatwierdzony do wgrywania"
    if 400 <= kod < 500:
        return "odrzucone_zadanie", "", "Open Cloud odpowiedział HTTP %d" % kod
    if not kod:
        return "nieznane", "", "nie da się odczytać kodu HTTP z odpowiedzi"
    if dane is None:
        return "nieznane", "", "HTTP %d, ale treści odpowiedzi nie da się odczytać" % kod
    return "nieznane", "", "HTTP %d bez numeru operacji" % kod
