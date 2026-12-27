# -*- coding: utf-8 -*-
"""Gdzie jest program luau: zmienna LUAU, ścieżka wpisana w narzedzia/bin/gdzie_luau.txt, narzedzia/bin/luau.exe, na końcu PATH.

Bierze pierwszy, który da się uruchomić. Smart App Control w Windows potrafi odrzucić świeżą kopię luau.exe, a dopuszczać
wcześniejszą w innym miejscu; wtedy wpisz ścieżkę dopuszczonego pliku do gdzie_luau.txt. Zabezpieczenia nie wyłączamy i nie obchodzimy."""
import os, shutil, subprocess
if os.name == "nt":  # niższy priorytet dla podglądów i testów (dziedziczą go luau i node): na tym samym komputerze ktoś gra
    import ctypes, struct

    def _wolniejsze():  # maska wątków z rdzeni najniższej klasy (oszczędnych); gdy wszystkie są takie same, druga połowa
        n = ctypes.c_ulong(0)
        f = ctypes.windll.kernel32.GetSystemCpuSetInformation
        f(None, 0, ctypes.byref(n), None, 0)
        b, p, w = ctypes.create_string_buffer(n.value), 0, []
        if not f(b, n.value, ctypes.byref(n), None, 0):
            return 0
        while p < n.value:
            ile, _, _, grupa, nr, _, _, _, klasa = struct.unpack_from("<IIIHBBBBB", b.raw, p)
            w += [(klasa, nr)] if grupa == 0 else []
            p += ile
        naj = min(k for k, _ in w)
        cz = [nr for k, nr in w if k == naj]
        return sum(1 << nr for nr in (cz if len(cz) < len(w) else sorted(cz)[len(cz) // 2:]))
    try:
        ctypes.windll.kernel32.SetPriorityClass(ctypes.c_void_p(-1), 0x4000)
        _stan = ctypes.c_int(0)
        if ctypes.windll.shell32.SHQueryUserNotificationState(ctypes.byref(_stan)) == 0 and _stan.value in (2, 3):  # działa gra na pełnym ekranie: szybkie rdzenie zostają dla niej
            _maska = _wolniejsze()
            if _maska:
                ctypes.windll.kernel32.SetProcessAffinityMask(ctypes.c_void_p(-1), ctypes.c_size_t(_maska))
    except Exception:  # to tylko uprzejmość: brak tej funkcji w systemie niczego nie psuje
        pass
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
