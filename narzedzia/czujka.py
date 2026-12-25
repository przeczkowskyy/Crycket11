# -*- coding: utf-8 -*-
"""Czeka, aż w oknie Crycket11 skończy się Play (najwyżej 58 minut), i wtedy kończy się kodem 0. Uruchamiać w tle, gdy gra Paweł: python -B narzedzia/czujka.py"""
import sys, os, time, io, contextlib
TU = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [TU, os.path.join(os.path.dirname(TU), "tools")]
import okno, studio_mcp as SM
t = time.time()
while time.time() - t < 3500:
    gra = True
    try:
        with contextlib.redirect_stdout(io.StringIO()), SM.StudioMCP(timeout=30) as s:
            gra = okno.Okno(s).tryb == "Play"
    except SystemExit as e:
        gra = True  # kod 4: gra człowiek
    except Exception as e:
        print("odczyt:", str(e)[:120], flush=True)
    if not gra:
        print("koniec gry po %d s" % (time.time() - t)); os._exit(0)
    time.sleep(20)
print("nadal gra"); os._exit(1)
