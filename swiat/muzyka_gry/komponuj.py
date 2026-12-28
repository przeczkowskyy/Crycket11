# -*- coding: utf-8 -*-
"""Liczy muzykę gry od nut do pliku.
    PYTHONUTF8=1 python -B swiat/muzyka_gry/komponuj.py plac              → assets/audio/muzyka/crycket11_plac.ogg i ścieżki w robocze/muzyka_gry/
    PYTHONUTF8=1 python -B swiat/muzyka_gry/komponuj.py boisko --szkic    → tylko robocze/muzyka_gry/boisko.npy i pomiary, bez pliku ogg
    PYTHONUTF8=1 python -B swiat/muzyka_gry/komponuj.py plac --nuty       → sama kontrola współbrzmień, bez liczenia dźwięku
Pierwszy raz: swiat/muzyka_gry/pobierz.py. Pomiary gotowego pliku: swiat/muzyka_gry/pomiary.py."""
import ctypes, json, os, sys, time
os.environ.update(OMP_NUM_THREADS="2", OPENBLAS_NUM_THREADS="2")
if os.name == "nt": ctypes.windll.kernel32.SetPriorityClass(ctypes.c_void_p(-1), 0x4000)  # poniżej normalnego
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np  # noqa: E402
import brzmienia as I  # noqa: E402
import kompozycja, miks, wspolbrzmienia  # noqa: E402
from krainy import KRAINY  # noqa: E402
KOR = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); ROB = os.path.join(KOR, "robocze", "muzyka_gry"); CEL = os.path.join(KOR, "assets", "audio", "muzyka")


def main(nazwa, *op):
    t = time.time(); K = KRAINY[nazwa]
    if "--nuty" in op: I.dzwiek = lambda *a: (np.zeros((10, 2), np.float32), 0.0); I.uderzenie = lambda *a: (np.zeros((10, 2), np.float32), 0.0)
    u = kompozycja.FORMY[K["forma"]](K); print("%s: %d taktów, %.3f s pętli, %d nut, %.0f s liczenia" % (nazwa, u.takty, u.N / I.R, len(u.spis), time.time() - t)); print("wiersz do UTWORY w zrodla/klient/Muzyka.luau:  %s = { petla = %d / %d, taktow = %d }," % (nazwa, u.N, I.R, u.takty)); wspolbrzmienia.raport(u.spis)
    if "--nuty" in op: return
    I.zapisz_stroj(); x, sc = u.zloz(K["sala"], 1.0, K.get("poziomy")); c = miks.lufs(x)
    print("grupy względem całości (LUFS):", "  ".join("%s %+.1f" % (g, miks.lufs(y) - c) for g, y in sorted(sc.items(), key=lambda q: -miks.lufs(q[1]))))
    y = miks.mistrz(x, K.get("barwa", ())); os.makedirs(ROB, exist_ok=True); np.save(os.path.join(ROB, nazwa + ".npy"), y.astype(np.float32)); np.savez(os.path.join(ROB, nazwa + "_sciezki.npz"), **{g: v.astype(np.float32) for g, v in sc.items()})
    json.dump([list(map(lambda v: v if isinstance(v, str) else float(v), q)) for q in u.spis], open(os.path.join(ROB, nazwa + "_nuty.json"), "w", encoding="utf-8"))
    print("całość %.1f LUFS, szczyt %.2f dB, razem %.0f s" % (miks.lufs(y), 20 * np.log10(np.abs(y).max()), time.time() - t))
    if "--szkic" not in op: p = os.path.join(CEL, "crycket11_" + nazwa + ".ogg"); print(p, "%.2f MB" % (miks.zapisz(y, p, K.get("jakosc", 3.0)) / 1e6))


if __name__ == "__main__":
    main(*sys.argv[1:])
