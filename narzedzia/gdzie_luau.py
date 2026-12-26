# -*- coding: utf-8 -*-
"""Gdzie jest program luau: zmienna LUAU, ścieżka wpisana w narzedzia/bin/gdzie_luau.txt, narzedzia/bin/luau.exe, na końcu PATH.

Bierze pierwszy, który da się uruchomić. Smart App Control w Windows potrafi odrzucić świeżą kopię luau.exe, a dopuszczać
wcześniejszą w innym miejscu; wtedy wpisz ścieżkę dopuszczonego pliku do gdzie_luau.txt. Zabezpieczenia nie wyłączamy i nie obchodzimy."""
import os, shutil, subprocess
if os.name == "nt":  # niższy priorytet dla podglądów i testów (dziedziczą go luau i node): na tym samym komputerze ktoś gra
    import ctypes
    ctypes.windll.kernel32.SetPriorityClass(ctypes.c_void_p(-1), 0x4000)
BIN = os.path.join(os.path.dirname(os.path.abspath(__file__)), "bin")
_jest = None


def luau():
    global _jest
    if _jest:
        return _jest
    wpis = os.path.join(BIN, "gdzie_luau.txt")
    wpis = open(wpis, encoding="utf-8").read().strip() if os.path.exists(wpis) else None
    for p in (os.environ.get("LUAU"), wpis, os.path.join(BIN, "luau.exe"), shutil.which("luau")):
        if p and os.path.exists(p):
            try:
                subprocess.run([p, "--help"], capture_output=True, timeout=20)
            except OSError:
                continue
            _jest = p
            return p
    raise SystemExit("Brak programu luau, który da się uruchomić. Pobierz wydanie z https://github.com/luau-lang/luau/releases do narzedzia/bin/ albo ustaw zmienną LUAU.")


if __name__ == "__main__":
    print(luau())
