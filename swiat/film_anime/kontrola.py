# -*- coding: utf-8 -*-
"""Kontrola gotowego filmu anime (ok. 40 s): zapis pliku, czarne i zacięte klatki, pętla (ostatnia klatka → pierwsza), błyski (najwyżej 3 na sekundę), głośność, szczyt i chwile, które mają być ciche.
PYTHONUTF8=1 python -B swiat/film_anime/kontrola.py [plik.mp4]                 domyślnie robocze/film_anime/film_anime.mp4; kod 1: coś jest źle
PYTHONUTF8=1 python -B swiat/film_anime/kontrola.py --kopia [plik.mp4]         dwie lżejsze kopie (przy filmie dłuższym niż minuta trzecia, <plik>_wyslij.mp4, z dźwiękiem AAC na telefon): <plik>_telefon.mp4 do wysłania w rozmowie (poniżej 29 MB, dźwięk MP3, bo podgląd w VS Code nie gra AAC) i <plik>_tiktok.mp4 do wrzucenia (poniżej 72 MB)"""
import json, os, re, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
import numpy as np
TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(TU))
sys.path[:0] = [TU, os.path.join(KOR, "swiat", "film_promo")]
import odcinek as OD  # noqa: E402
import scenariusz as SC  # noqa: E402
FILM = os.path.join(OD.DOM, OD.NAZWA + ".mp4")
CISZA, STOI = SC.CISZA, SC.STOI  # gdzie ma być cicho i gdzie obraz ma prawie stać
CZARNE = getattr(SC, "CZARNE", [])  # gdzie kadr ma być zupełnie czarny, na przykład cięcie przez ciemność


def polecenie(*a):
    return subprocess.run(a, capture_output=True, stdin=subprocess.DEVNULL)


def gdzie(f):
    k, x = SC.gdzie(int(f))
    return "%s %d (klatka %d, %.1f s)" % (k, x, f, f / SC.KL)


def zapis(p):
    d = json.loads(polecenie("ffprobe", "-v", "error", "-show_streams", "-show_format", "-of", "json", p).stdout)
    o = next(s for s in d["streams"] if s["codec_type"] == "video"); a = next((s for s in d["streams"] if s["codec_type"] == "audio"), None)
    zle = []
    print("plik     %s × %s, %s kl./s, %s, %s, %.2f s, %.1f MB, dźwięk %s" % (o["width"], o["height"], o["r_frame_rate"], o["codec_name"], o["pix_fmt"], float(d["format"]["duration"]), int(d["format"]["size"]) / 1e6, a and "%s %s Hz, %s kan." % (a["codec_name"], a["sample_rate"], a["channels"])))
    if (o["width"], o["height"]) != SC.ROZMIAR: zle.append("zły rozmiar kadru")
    if o["r_frame_rate"] != "30/1": zle.append("zła liczba klatek na sekundę")
    if abs(float(d["format"]["duration"]) - SC.N / SC.KL) > 0.1: zle.append("zła długość")
    if a is None: zle.append("brak dźwięku")
    return zle


def obraz(p):
    w, h = 108, 192
    b = polecenie("ffmpeg", "-v", "error", "-i", p, "-vf", "scale=%d:%d:flags=area" % (w, h), "-f", "rawvideo", "-pix_fmt", "rgb24", "-").stdout
    x = np.frombuffer(b, np.uint8).reshape(-1, h, w, 3).astype(np.float32)
    zle = []
    if len(x) != SC.N: zle.append("klatek jest %d zamiast %d" % (len(x), SC.N))
    j = x.mean((1, 2, 3)); r = np.abs(np.diff(x, axis=0)).mean((1, 2, 3))
    czarne = [f for f in np.where((j < 5) & (x.max((1, 2, 3)) < 40))[0] if not any(a <= f < b for a, b in CZARNE)]  # same oczy w ciemności to nie pusta klatka
    if len(czarne): zle.append("czarne klatki: " + ", ".join(gdzie(f) for f in czarne[:6]))
    biale = np.where(j > 250)[0]
    if len(biale) > 6: zle.append("%d białych klatek, pierwsza: %s" % (len(biale), gdzie(biale[0])))
    i = 0
    while i < len(r):  # zacięcia: dłużej niż 5 takich samych klatek poza miejscami, gdzie obraz ma stać
        k = i
        while k < len(r) and r[k] < 0.02: k += 1
        if k - i > 5 and not any(a - 2 <= i and k <= b + 2 for a, b in STOI): zle.append("obraz stoi %d klatek od: %s" % (k - i, gdzie(i)))
        i = max(k, i + 1)
    petla = np.abs(x[-1] - x[0]).mean()
    zwykle = np.median(r[:46])
    print("obraz    %d klatek, jasność średnio %.0f, pętla: różnica ostatniej i pierwszej klatki %.2f (sąsiednie na początku filmu: %.2f)" % (len(x), j.mean(), petla, zwykle))
    if petla > max(6, 6 * zwykle):
        if OD.NR < 3: zle.append("pętla skacze: ostatnia klatka różni się od pierwszej o %.1f" % petla)
        else: print("         od odcinka 3 film kończy się zapowiedzią następnego, więc różnica z pierwszą klatką to nie błąd")
    return zle


def blyski(p):
    import blyski as B
    B.gdzie, B.plan.KOLEJ, B.plan.START = gdzie, SC.KOLEJ, {k: s["od"] for k, s in SC.SCENY.items()}
    return ["miga częściej niż 3 razy na sekundę"] if B.sprawdz("pion", p) else []


def dzwiek(p):
    t = polecenie("ffmpeg", "-hide_banner", "-nostats", "-i", p, "-af", "ebur128=peak=true", "-f", "null", "-").stderr.decode("utf-8", "replace").split("Summary:")[-1]
    I, TP = float(re.search(r"I:\s+(-?[\d.]+)", t)[1]), float(re.search(r"Peak:\s+(-?[\d.]+)", t)[1])
    x = np.frombuffer(polecenie("ffmpeg", "-v", "error", "-i", p, "-f", "f32le", "-ac", "2", "-ar", "48000", "-").stdout, np.float32).reshape(-1, 2)
    zle = []
    print("dźwięk   %.1f LUFS, szczyt prawdziwy %.1f dB, %.3f s" % (I, TP, len(x) / 48000))
    if not -13.5 <= I <= -10: zle.append("głośność %.1f LUFS poza −13,5…−10" % I)
    if TP > -0.5: zle.append("szczyt %.1f dB, za blisko przesterowania" % TP)
    db = lambda a, b: 20 * np.log10(np.sqrt((x[int(a * 1600):int(b * 1600)] ** 2).mean()) + 1e-7)
    for a, b, co in CISZA:
        g = db(a, b + 1)
        print("         cisza %s (%d–%d): %.0f dB" % (co, a, b, g))
        if g > -34: zle.append("%s ma być cicho, a jest %.0f dB" % (co, g))
    print("         " + ", ".join("%s %.0f" % (k, db(s["od"], s["do"])) for k, s in SC.SCENY.items()) + " dB")
    return zle


# dwie kopie: „telefon” dla Pawła (wysyłka do 30 MB, VS Code nie gra AAC) i „tiktok” do wrzucenia (aplikacja na Androidzie bierze do 72 MB)
KOPIE = {"telefon": (29e6, (26, 23), ["-c:a", "libmp3lame", "-b:a", "192k"], 192), "tiktok": (71e6, (64, 58), ["-c:a", "copy"], 256)}
if SC.N > 60 * SC.KL: KOPIE["wyslij"] = (29e6, (26, 23), ["-c:a", "aac", "-b:a", "192k"], 192)  # to samo co „telefon”, ale z dźwiękiem, który gra na telefonie


def kopia(p, ktora):
    wy, (granica, proby, audio, ka) = p[:-4] + "_%s.mp4" % ktora, KOPIE[ktora]
    dl = float(polecenie("ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", p).stdout)  # długość tego pliku: część odcinka jest krótsza niż cały film, więc dostaje więcej miejsca na sekundę
    for mb in proby:  # drugi raz tylko, gdy pierwszy wyszedł za duży
        kb = min(16000, int(mb * 8000 / dl) - ka); maly = ["-vf", "scale=720:1280:flags=lanczos"] if ktora != "tiktok" and dl > 60 else []  # film dłuższy niż minuta: na telefon mniejszy kadr zamiast kaszy
        r = polecenie("ffmpeg", "-y", "-v", "error", "-i", p, *maly, "-c:v", "libx264", "-preset", "slow", "-b:v", "%dk" % kb, "-maxrate", "%dk" % (kb * 1.4), "-bufsize", "%dk" % (kb * 2), "-pix_fmt", "yuv420p",
                      "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709", *audio, "-movflags", "+faststart", wy)
        if r.returncode: sys.exit(r.stderr.decode("utf-8", "replace")[:800])
        if os.path.getsize(wy) < granica: break
    print(wy, "%.1f MB" % (os.path.getsize(wy) / 1e6))


if __name__ == "__main__":
    a = [x for x in sys.argv[1:] if not x.startswith("--")]
    p = a[0] if a else FILM
    if "--kopia" in sys.argv:
        with ThreadPoolExecutor(2) as pula: list(pula.map(lambda k: kopia(p, k), KOPIE))
        sys.exit(0)
    with ThreadPoolExecutor(4) as pula:
        zle = [z for w in pula.map(lambda f: f(p), (zapis, obraz, dzwiek, blyski)) for z in w]
    print("\n".join("ŹLE: " + z for z in zle) or "wszystko dobrze")
    sys.exit(1 if zle else 0)
