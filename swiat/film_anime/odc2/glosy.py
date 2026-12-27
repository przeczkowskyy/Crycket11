# -*- coding: utf-8 -*-
"""Głosy odcinka 2 (japońskie). Narzędzia są wspólne z odcinkiem 1 (../glosy.py: aktor Irodori-TTS, zmiana tempa, wysokości i gardła, Whisper); tutaj jest obsada, wybrane podejścia i ułożenie na osi czasu.
PYTHONUTF8=1 python -B swiat/film_anime/odc2/glosy.py                    → robocze/film_anime2/dzwiek/glosy_surowe.npy (czyta je dzwiek.py)
PYTHONUTF8=1 python -B swiat/film_anime/odc2/glosy.py czasy              → to samo i nowy glosy.json (kto, od, do, głośność klatka po klatce); uwaga: według niego ruszają się dzioby i usta w gotowych klatkach
PYTHONUTF8=1 python -B swiat/film_anime/odc2/glosy.py generuj [folder …] → brakujące podejścia do robocze/film_anime2/glosy_podejscia/
PYTHONUTF8=1 python -B swiat/film_anime/odc2/glosy.py sprawdz [plik.wav] → Whisper odczytuje, co słychać, i porównuje z „jp” ze scenariusza"""
import ctypes, functools, importlib.util, json, math, os, sys
os.environ.update(ODC="2", OMP_NUM_THREADS="4", OPENBLAS_NUM_THREADS="4")
if os.name == "nt": ctypes.windll.kernel32.SetPriorityClass(ctypes.c_void_p(-1), 0x4000)  # poniżej normalnego: komputer dzielimy z resztą ekipy
import numpy as np
from scipy.io import wavfile
from scipy.signal import butter, sosfilt, sosfiltfilt
TU = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [os.path.dirname(TU)]
import odcinek as OD  # noqa: E402
import scenariusz as S  # noqa: E402
_p = importlib.util.spec_from_file_location("glosy_wspolne", os.path.join(OD.WSP, "glosy.py")); W = importlib.util.module_from_spec(_p); _p.loader.exec_module(W)
R, KL, N, P = W.R, W.KL, W.N, W.P
W.POD = POD = os.path.join(OD.DOM, "glosy_podejscia"); W.WY = WY = os.path.join(OD.DOM, "dzwiek")

# ------------------------------------------------------------------ obsada; wzory/<kto>.npy to głosy z odcinka 1 (narrator g03n1/002, kotek g08k2/001, kotek2 g05k1/002, goryl g14o3/005, pingwin g18p1/002, golab g09d/003)
OPIS = dict(goryl=W.OPIS["goryl"], dama="A mature diva's voice, mid-high register, full, vibrant, playful and imperious.", krol="A kind king's voice, a deep bass man with a warm, round, velvety texture and strong chest resonance.",
            mama="A warm, gentle adult woman's voice, medium register, soft, clear and motherly.", szary="A bored young man's voice, mid-low register, flat, nasal and lazy.")
W.OPIS = OPIS
_HUSS = "[sharp exertion shouts]<forceful>ハスッ！　ハスッ！　ハスッ！</forceful>"
ROLE = {  # folder: (kwestia z uwagami dla aktora, opis gry, głos: nazwa z OPIS albo wzór „folder/numer”, najwyżej tyle odcinków po 40 ms)
    "g01b": ("[serious, dramatic narration]誰もが、ひとりだと思っていた。", "A grave, weighty movie-trailer narration. Low and restrained, brisk but heavy, with a falling, ominous finish.", "wzory/narrator", 52),
    "g02a": ("[low, tense, dramatic]<emphasis>違う。</emphasis>", "One heavy, decisive word in a dramatic movie-trailer narration. Low, intense, final.", "wzory/narrator", 16),
    "g03a": ("[warm, determined narration]パパを、<emphasis>迎えに来た。</emphasis>", "A dramatic movie-trailer narration with quiet warmth and iron determination. Low, steady, building, strong ending.", "wzory/narrator", 30),
    "g06a": ("[dramatic, proud announcement]<forceful>第二話！</forceful>", "A bold, theatrical title call of an anime episode, projected and proud, strong ending.", "wzory/narrator", 26),
    "g16b": ("[hushed, full of wonder]小さな羽ばたきが……", "A hushed, awestruck movie-trailer narration. Almost a whisper, very close to the microphone, every word clear, left hanging.", "wzory/narrator", 45),
    "g17a": ("[low, intense, ominous]<forceful>嵐になる。</forceful>", "An epic movie-trailer narration at its peak. Low, powerful, inevitable, strong final word.", "wzory/narrator", 21),
    "g27a": ("[serious, mysterious]あと、<emphasis>四匹。</emphasis>", "A movie-trailer narration ending with an open challenge to the audience. Low, inviting, intriguing.", "wzory/narrator", 22),
    "g07a": ("[furious, bestial roar]<forceful>ウオオオオッ！！</forceful>", "A gigantic beast charges and roars with all his might, one huge, deep, savage battle roar.", "goryl", 16),
    "gma": ("[muffled, struggling]んんーっ！　んーっ！", "A huge man with his mouth covered by wool struggles and grumbles, muffled, comically angry.", "goryl", 18),
    "gpb": ("[sobbing loudly, comical]<forceful>うおおおーん！</forceful>", "A huge, tough man bursts into loud, deep, comical sobbing because he is so moved.", "goryl", 55),
    "g09a": ("[deadpan, curt]使え。", "A tough old coach gives a one-word order. Deadpan, dry, curt.", "wzory/golab", 12),
    "gha": ("[muffled, deadpan]んん。", "A tough old coach with his mouth covered grunts once, completely unimpressed.", "wzory/golab", 10),
    "g10a": ("[calm, hushed, focused]赤と、青。", "The cool hero of an anime calmly names his secret technique. Quiet, focused, mysterious, each word clear.", "wzory/kotek", 19),
    "g11a": ("<whisper>[soft, breathy]ニャー。</whisper>", "A single tiny, soft, whispered meow, very close to the microphone.", "wzory/kotek2", 12),
    "mka": ("[muffled, indignant]んにゃーっ！", "The cool hero of an anime has just been wrapped up in wool and protests, muffled and offended, like a cat.", "wzory/kotek2", 20),
    "mia": ("[playful, excited, short]にゃっ！", "A cool young man suddenly behaves like a playful kitten: one short, bright, delighted meow.", "wzory/kotek2", 14),
    "g13b": ("[calm, brave, gentle]あとは、ぼくに<emphasis>任せて。</emphasis>", "A tiny child stands in front of a big friend to protect him. Small voice, calm, brave, completely sure, no shouting.", "wzory/pingwin", 45),
    "g15a": ("[determined, effortful shout]えいっ！", "A tiny child kicks a ball with all their might. A short, brave, squeaky battle cry.", "wzory/pingwin", 10),
    "g19b": ("[heroic battle cry]<forceful>こちょう、らんぶ！</forceful>", "A tiny child hero shouts the name of a legendary ultimate technique. Bright, brave, powerful, epic, every syllable clear.", "wzory/pingwin", 45),
    "hgo": (_HUSS, "A giant beast throwing punches, very deep, short, explosive exhalations, one after another.", "goryl", 45),
    "hgl": (_HUSS, "A tough old coach shadow-boxing, short, dry, sharp exhalations, one after another.", "wzory/golab", 45),
    "hko": (_HUSS, "A young man training hard, short sharp breathy exertion shouts, strong exhalations, one after another.", "wzory/kotek", 45),
    "hpi": (_HUSS, "A tiny child training like a boxer, short, sharp, squeaky exertion shouts, one after another.", "wzory/pingwin", 45),
    "pajD": ("[haughty, triumphant declaration]<forceful>王冠は、いただくわ！</forceful>", "A proud, glamorous anime villainess, a noble diva, claims a stolen crown. Grand, theatrical, self-satisfied, every word savored.", "dama", 46),  # podejście 002 jest wzorem jej głosu
    "laa": ("[haughty noblewoman laugh]<forceful>オーッホッホッホッホッ！</forceful>", "The famous high-pitched, haughty laugh of an anime noblewoman with the back of her hand at her mouth. Bright, theatrical, contagious, every ho clearly separated and rhythmic.", "pajD/002", 50),
    "lab": ("[haughty noblewoman laugh]オーホホホホホホッ！", "The famous high-pitched, haughty laugh of an anime noblewoman with the back of her hand at her mouth. Light, sparkling, fast and rhythmic.", "pajD/002", 45),
    "lac": ("<forceful>[loud, haughty, high-pitched laughter]おーっほっほっほっほっほ！</forceful>", "A glamorous anime villainess throws her head back and laughs, high, piercing, bouncing, clearly articulated ho, ho, ho.", "pajD/002", 55),
    "g05a": ("[haughty, triumphant]<fast><forceful>王冠は、いただくわ！</forceful></fast>", "A proud, glamorous anime villainess, a noble diva, claims a stolen crown. Quick, sharp, theatrical, self-satisfied.", "pajD/002", 34),
    "g08a": ("[amused, condescending]あらあら。", "A glamorous anime villainess looks at a pathetic attack with bored amusement. Light, melodic, condescending.", "pajD/002", 20),
    "g12c": ("[delighted, enraptured]<fast>まあ<emphasis>素敵っ！</emphasis></fast>", "A glamorous diva falls in love with her own new dress. A delighted, breathless, singing exclamation.", "pajD/002", 45),
    "g14a": ("[mocking, amused]パワー、ツー？", "A glamorous anime villainess reads a pathetic number aloud, highly amused, rising in disbelief.", "pajD/002", 20),
    "g18a": ("[dumbfounded]……え？", "A proud villainess suddenly realizes something is terribly wrong. One tiny, blank, rising sound.", "pajD/002", 14),
    "g21a": ("[panicked, breathless]<fast>ちょ、待っ</fast>", "A proud villainess panics and loses all her elegance, words tumbling out, cut off in the middle.", "pajD/002", 16),
    "g25c": ("[flustered, embarrassed, angry]<fast>べっ別にあんたのためじゃないわ！</fast>", "A proud anime tsundere, blushing hard, furiously denies that she cares. Stuttering at the start, fast, sharp, higher and higher.", "pajD/002", 90),
    "g26a": ("[huffy, offended]<forceful>ふんっ！</forceful>", "A proud anime tsundere turns her head away with a sharp, offended huff.", "pajD/002", 13),
    "are": ("[screaming while being spun around, comical]<forceful>あ〜れ〜〜！</forceful>", "A noble lady in a period comedy is spun round and round by her own thread and wails, comical, wobbling, drawn out.", "pajD/002", 28),
    "paz": ("<whisper>[yawning, bored]ふわぁ……</whisper>", "A bored noble lady yawns elegantly, soft and breathy.", "pajD/002", 24),
    "tatB": ("[quiet, proud, tender]お前が、<emphasis>王だ。</emphasis>", "A king tells his little son that the crown now belongs to him. Quiet, warm, deeply proud, slow and gentle.", "krol", 32),  # podejście 006 jest wzorem jego głosu
    "g23b": ("[overwhelmed with emotion, crying shout]<forceful>息子よーーっ！</forceful>", "A dignified king loses all composure and runs to his lost son, voice breaking, sobbing with joy, one long drawn-out shout.", "tatB/006", 55),
    "g24a": ("[quiet, proud, tender]お前が、<emphasis>王だ。</emphasis>", "A king whispers to his little son that the crown now belongs to him. Quiet, warm, deeply proud, a smile and tears in the voice.", "tatB/006", 24),
    "hta": (_HUSS, "A deep-voiced king cheering like a boxer in training, short, sharp, resonant exhalations, one after another.", "tatB/006", 45),
    "hma": (_HUSS, "A gentle mother suddenly fierce, training like a boxer, short, sharp exertion shouts, one after another.", "mama", 45),
    "hsz": ("[bored, deadpan exhalations]ハスッ。　ハスッ。　ハスッ。", "An unimpressed young man joins the training chant without any enthusiasm, flat, short, breathy, one after another.", "szary", 45),
    "aps": ("[about to sneeze, then a sudden sneeze]はっ……はっ……<forceful>ハックション！</forceful>", "A bored young man fights a sneeze with two shaky breaths, then one explosive sneeze.", "szary", 45),
}
W.ROLE = ROLE


# ------------------------------------------------------------------ kwestie na osi czasu
NAJW = [620]  # najwyższy ton, jakiego szuka analiza wysokości: dama i dziecko mówią wyżej niż reszta
_wys = W.wysokosc
W.wysokosc = lambda x, fmin=65, fmax=None, krok=0.005: _wys(x, fmin, fmax or NAJW[0], krok)
WYSOCY = ("pajeczyca", "pingwin", "mama")


def K(p, od, do, db, ton=1.0, gardlo=1.0, chrypa=0.0, sala=(0.1, 1.2), strona=0.0, **o):
    """podejście, od, do (klatki filmu), głośność (LUFS samej kwestii), ton, gardło, chrypa, pogłos (ile, sekundy), strona; pauza: najdłuższa cisza w środku (s); czesci: (od, do w sekundach pliku, ile razy dłużej …); utnij: urwane równo w „do”, tempo × tyle"""
    return dict(o, p=p, od=od, do=do, db=db, ton=ton, gardlo=gardlo, chrypa=chrypa, sala=sala, strona=strona)


WYBRANE = dict(
    g01=K("g01b/007", 3, 47.6, -17, 0.92, 0.95, sala=(0.10, 1.2)), g02=K("g02a/007", 52, 70, -16, 0.86, 0.95, sala=(0.16, 1.6)), g03=K("g03a/006", 73, 107.5, -15, 0.94, 0.95, sala=(0.12, 1.4)),
    g05=K("g05a/005", 150, 179.4, -14, sala=(0.14, 1.5)), g06=K("g06a/005", 182, 211.5, -14.5, 0.88, 0.95, sala=(0.14, 1.2)), g07=K("g07a/001", 218, 235.5, -13.5, 0.85, 0.82, 0.25, (0.12, 1.2)),
    g08=K("g08a/003", 249, 264, -15, sala=(0.12, 1.3), pauza=0.05), g09=K("g09a/002", 276, 284, -14.5, 0.95, sala=(0.0, 1.0), utnij=1.0), g10=K("g10a/006", 302, 323.4, -16, 0.92, sala=(0.16, 1.4), pauza=0.12),
    g11=K("g11a/002", 328, 335, -29, sala=(0.0, 1.0)), g12=K("g12c/008", 385, 407.3, -14, sala=(0.14, 1.5), pauza=0.05), g13=K("g13b/008", 468.5, 503, -15.5, 1.0, 1.06, sala=(0.08, 1.4), pauza=0.10),
    g14=K("g14a/007", 504, 517.6, -14, sala=(0.10, 1.2), pauza=0.04), g15=K("g15a/003", 538, 544.5, -14.5, 1.0, 1.08, sala=(0.05, 0.8)), g16=K("g16b/004", 594, 621.6, -17, 0.94, 0.95, sala=(0.12, 1.6)),
    g17=K("g17a/006", 720.5, 743.5, -13.5, 0.88, 0.95, sala=(0.14, 1.6)), g18=K("g18a/001", 758.5, 767.5, -17, sala=(0.10, 1.2)), g19=K("g19b/001", 771, 791.8, -12.5, 1.0, 1.06, sala=(0.20, 2.0), czesci=[(0.055, 0.215, 0.6), (0.215, 0.345, 0.35), (0.345, 0.42, 0.9), (0.42, 0.70, 0.4), (0.70, 0.78, 0.7), (0.78, 0.95, 0.5), (0.95, 1.12, 0.35), (1.12, 1.20, 0.9), (1.20, 1.44, 0.5)]),
    g21=K("g21a/005", 864.3, 876.0, -14, sala=(0.0, 1.0), utnij=0.9), g23=K("g23b/006", 984, 1007, -14, 1.0, 0.97, sala=(0.16, 1.8), czesci=[(0.015, 0.30, 0.42), (0.30, 0.46, 0.55), (0.46, 0.53, 0.4), (0.53, 0.66, 0.95), (0.66, 0.90, 0.7), (0.90, 1.78, 0.16), (1.78, 2.04, 0.75)]),
    g24=K("g24a/006", 1019, 1043, -15.5, 0.96, 0.95, sala=(0.10, 1.4)), g25=K("g25c/001", 1092.3, 1127.4, -13.5, sala=(0.05, 0.9), pauza=0.03), g26=K("g26a/003", 1128, 1139, -14, sala=(0.08, 1.0)), g27=K("g27a/003", 1156, 1181, -15.5, 0.90, 0.95, sala=(0.14, 1.6)))
KTO = {q["id"]: q["kto"] for q in S.GLOSY}

# Śmiech pajęczycy to temat pingwina od końca, o oktawę wyżej: jego A D E F, jej A F E D. Klawesyn w muzyka.py powtarza go za nią.
A5, F5, E5, D5, A4 = 880.0, 698.46, 659.26, 587.33, 440.0
SMIECH = dict(  # id: (klatka, w której otwiera się samogłoska; podejście; początek „h”, początek i koniec samogłoski w sekundach; nuta; ile klatek; dB; o ile półtonów niżej zaczyna)
    g04=[(122, "lab/007", 0.000, 0.020, 0.390, A5, 7.4, 0, -5), (132, "lab/007", 0.415, 0.480, 0.600, F5, 3.3, 0, 0.8), (138, "lab/007", 0.605, 0.670, 0.770, E5, 3.2, 0, 0.8), (144, "lab/007", 0.785, 0.850, 0.985, D5, 4.2, 0.5, 0.8)],
    g14=[(518, "lab/001", 0.000, 0.020, 0.110, A5, 1.5, -2, -2), (520, "lab/001", 0.262, 0.320, 0.420, F5, 1.9, 0, 0.6), (523, "lab/001", 0.430, 0.495, 0.605, E5, 1.9, 0, 0.6), (526, "lab/001", 0.620, 0.685, 0.770, D5, 2.2, 0, 0.6)],
    smiech3=[(744, "lab/007", 0.415, 0.480, 0.600, F5, 2.1, 0, 0.6), (747, "lab/007", 0.605, 0.670, 0.770, E5, 2.0, -2, 0.6), (750, "lab/007", 0.785, 0.850, 0.985, D5, 2.6, -5, 0.4), (754, "lab/001", 0.950, 1.015, 1.095, A4, 2.6, -11, -4)])
SMIECH_DB = dict(g04=(-12.5, (0.05, 0.5)), g14=(-14, (0.04, 0.6)), smiech3=(-15, (0.05, 0.7)))

# Osiem „HUSS!”, po jednym na rękawicę, coraz wyżej: goryl, szary kot, gołąb, kotek, tata, mama, pingwin i na końcu wszyscy naraz
# kto; podejście; początek „h”, początek i koniec samogłoski; ile sekund ma trwać samogłoska; nuta (Hz); gardło; chrypa; głośność w paśmie mowy przez 6 klatek (dB); strona
HUSS = [
    ("goryl", "hgo/006", 0.690, 0.720, 0.815, 0.105, 110.0, 0.84, 0.25, -15.6, -0.35), ("szary", "hsz/008", 1.375, 1.420, 1.485, 0.095, 146.8, 1.0, 0.0, -15.4, 0.35), ("golab", "hgl/005", 0.755, 0.785, 0.850, 0.095, 196.0, 1.0, 0.0, -15.2, -0.30),
    ("kotek", "hko/005", 0.745, 0.780, 0.860, 0.100, 220.0, 0.97, 0.1, -14.9, 0.30), ("tata", "hta/002", 0.580, 0.615, 0.725, 0.105, 261.6, 0.95, 0.0, -14.6, -0.25), ("mama", "hma/003", 1.405, 1.440, 1.535, 0.100, 349.2, 1.0, 0.0, -14.3, 0.25),
    ("pingwin", "hpi/008", 0.655, 0.690, 0.775, 0.100, 523.3, 1.06, 0.0, -14.0, 0.0)]
RAZEM = [("goryl", "hgo/001", 0.100, 0.135, 0.215, 146.8), ("szary", "hsz/003", 1.415, 1.450, 1.540, 146.8), ("golab", "hgl/003", 0.735, 0.765, 0.840, 220.0), ("kotek", "hko/002", 1.440, 1.475, 1.565, 220.0), ("tata", "hta/007", 0.595, 0.630, 0.715, 293.7), ("mama", "hma/006", 1.265, 1.295, 1.355, 349.2), ("pingwin", "hpi/005", 0.060, 0.085, 0.180, 587.3)]
RAZEM_DB = -12.2

TLUM = ["../../film_anime/glosy_podejscia/g17%s/%03d" % (k, z) for z in (2, 3, 1) for k in "abcdefgh"]  # kibice z odcinka 1: 8 osób po 3 podejścia


def charakter(kto, x):  # barwa postaci: znane z odcinka 1 bez zmian, nowe tutaj
    if kto in ("goryl", "narrator", "kotek", "pingwin", "golab"): return W.charakter(kto, x)
    dol, prog, st, *pasma = dict(pajeczyca=(170, 0.22, 2.2, (300, 800, 1.5), (2300, 7000, 4)), tata=(55, 0.2, 2.6, (85, 210, 3.5), (1700, 4500, 3.5)), mama=(150, 0.22, 2.2, (2000, 5500, 3)), szary=(80, 0.2, 2.5, (1500, 4500, 3)))[kto]
    x = sosfilt(butter(2, dol, "high", fs=R, output="sos"), x); return W.eq(W.scisnij(x / np.abs(x).max(), prog, st), *pasma)


def zagraj(i):  # → gotowa kwestia mono, klatka początku, tempo
    q = WYBRANE[i]; kto = KTO[i]; NAJW[0] = 1000 if kto in WYSOCY else 620; dl = (q["do"] - q["od"]) / KL * R; cz = q.get("czesci"); x = W.wez(q["p"], not cz)
    if "pauza" in q: x = W.bez_pauz(x, q["pauza"])
    if cz: x = x[int(cz[0][0] * R):int(cz[-1][1] * R)]; t = min(1.0, dl / R / sum((b - a) * f for a, b, f in cz)); czas = lambda u: t * next((f for a, b, f in cz if cz[0][0] + u * (cz[-1][1] - cz[0][0]) < b), cz[-1][2])
    else: czas = t = q["utnij"] if "utnij" in q else min(1.0, dl / len(x))
    y = W.psola(x, czas, q["ton"], q["gardlo"], q["chrypa"]) if cz or abs(t - 1) > 0.01 or (q["ton"], q["gardlo"], q["chrypa"]) != (1, 1, 0) else x
    y = W.tnij(charakter(kto, y), zapas=(0.006, 0.03))[:int(dl)]; y = W.brzegi(y, 0.003, 0.004 if "utnij" in q else 0.02); return y * 10 ** ((q["db"] - W.glosno(y)) / 20), q["od"], t


def dokladnie(y, cel):  # wysokość kawałka co do ułamka półtonu: autokorelacja i parabola wokół spodziewanego okresu
    n = len(y); s = y * np.hanning(n); c = np.fft.irfft(np.abs(np.fft.rfft(s, 2 * n)) ** 2)[:n]; o = np.hanning(n); c = c / np.maximum(np.fft.irfft(np.abs(np.fft.rfft(o, 2 * n)) ** 2)[:n], 1e-3 * (o ** 2).sum()); a, b = int(R / cel / 1.3), min(n - 2, int(R / cel * 1.3)); k = a + int(np.argmax(c[a:b])); d = c[k - 1] - 2 * c[k] + c[k + 1]; return R / (k + (0.5 * (c[k - 1] - c[k + 1]) / d if d else 0))


def spiewaj(kto, x, kb, nuta, dl, podjazd=0.0, gardlo=1.0, chrypa=0.0, zywo=0.45):  # sylaba: x zaczyna się na „h”, samogłoska od próbki kb do końca minus 30 ms; → dźwięk o zadanej nucie i długości samogłoski (s) oraz próbka, w której się otwiera
    NAJW[0] = 1000 if kto in WYSOCY else 620; kc = len(x) - int(0.03 * R); u0, u1 = kb / len(x), kc / len(x); r = dl * R / (kc - kb); f = W.wysokosc(x); j = max(0, (kb - 1080) // 240); i = np.nonzero(f[j:max(j + 1, (kc - 1080) // 240)] > 0)[0] + j
    g = np.interp(np.arange(len(f)), i, f[i]) if len(i) else np.full(len(f), nuta); g = np.convolve(np.pad(g, 4, mode="edge"), np.ones(9) / 9, "valid"); g = (g / np.median(g[i] if len(i) else g)) ** zywo; pop = 1.0
    for _ in range(4):
        hz = lambda u: pop * nuta * g[min(len(g) - 1, max(0, int((u * len(x) - 1080) / 240)))] * 2 ** (podjazd / 12 * max(0.0, 1 - max(0.0, u - u0) / (0.45 * (u1 - u0))) ** 1.5)
        y = W.psola(x, lambda u: r if u0 <= u < u1 else 1.0, 1.0, gardlo, chrypa, hz=hz); a = kb + int(0.45 * dl * R); b = kb + int(0.95 * dl * R); q = dokladnie(y[a:b], nuta) if b - a > 2.5 * R / nuta else nuta; pop *= nuta / q if 0.8 < nuta / q < 1.25 else 1.0
    return y, kb


def smiech(i):  # → śmiech mono, klatka początku
    w = np.zeros(P(40)); p0 = SMIECH[i][0][0] - 3
    for f, p, a, b, c, nuta, dl, db, pod in SMIECH[i]:
        x = W.wez(p, False)[max(0, int(a * R)):int((c + 0.03) * R)]; y, k = spiewaj("pajeczyca", x, int((b - a) * R), nuta, dl / KL, pod); y = y / np.abs(y).max(); m = int(0.006 * R); s = y.copy(); sr = lambda q: np.sqrt((sosfiltfilt(butter(2, [900, 9000], "band", fs=R, output="sos"), y)[q] ** 2).mean() + 1e-12)
        if b - a > 0.03: h = np.clip(20 * np.log10(sr(slice(k, k + int(0.06 * R))) / sr(slice(max(0, k - int(0.045 * R)), k - m))) - 9, 0, 20); s *= 10 ** (np.interp(np.arange(len(y)), [0, k - m, k + m], [h, h, 0]) / 20)  # „h” musi być słychać: bez niego robi się „o o o”
        s = s[:k + int((dl / KL + 0.02) * R)]; s = W.brzegi(s, 0.002, 0.03) * 10 ** (db / 20); q = P(f - p0) - k; n = max(0, -q); w[q + n:q + len(s)] += s[n:]
    w = charakter("pajeczyca", w); db, _ = SMIECH_DB[i]; return w * 10 ** ((db - W.glosno(w)) / 20), p0


def pasmo(x, od=300, do=4000):
    return sosfiltfilt(butter(4, [od, do], "band", fs=R, output="sos"), x, axis=0)


def huss(kto, p, a, b, c, dl, nuta, gardlo=1.0, chrypa=0.0, syk=0.13):  # jeden okrzyk jak w odcinku 1: ostre „h”, krótka samogłoska, syczące „ss” → mono i próbka, w której otwiera się samogłoska
    x = W.wez(p, False)[int(a * R):int((c + syk) * R)]; k0 = int((b - a) * R); NAJW[0] = 1000 if kto in WYSOCY else 620; f = W.wysokosc(x)[k0 // 240:int((c - a) * R) // 240]; f = f[f > 0]; f = np.median(f) if len(f) else nuta; r = dl / (c - b); u0, u1 = (b - a) * R / len(x), (c - a) * R / len(x); k1 = k0 + int(dl * R); pop = nuta / f
    for _ in range(3): y = W.psola(x, lambda u: r if u0 <= u < u1 else 1.0, pop, gardlo, chrypa); q = dokladnie(y[k0 + int(0.2 * dl * R):k1], nuta); pop *= nuta / q if 0.8 < nuta / q < 1.25 else 1.0
    y = charakter(kto, y); g = sosfiltfilt(butter(4, [4500, 12000], "band", fs=R, output="sos"), y); m = lambda q: np.sqrt((q ** 2).mean() + 1e-12); s = np.clip(-5 - 20 * np.log10(m(g[k1 + 480:k1 + 3360]) / m(y[k0:k1])), -6, 12); h = np.clip(-7 - 20 * np.log10(m(y[max(0, k0 - 1400):max(1, k0 - 240)]) / m(y[k0:k1])), 0, 12); j = int(0.008 * R)
    y = np.tanh(2.0 * y / np.abs(y[k0:k1]).max()) * 10 ** (np.interp(np.arange(len(y)), [0, k0 - j, k0 + j, k1, k1 + 2 * j, len(y)], [h, h, 0, 0, s, s]) / 20); n = int(0.05 * R); y[-n:] *= np.linspace(1, 0, n); y[:96] *= np.linspace(0, 1, 96); return y, k0


def na_strony(y, strona):
    return np.stack([y * min(1, 1 - strona), y * min(1, 1 + strona)], 1)


def okrzyki(sam=False):  # osiem „HUSS!” na osobnej ścieżce; sam=True: tylko głośność dla ust
    from muzyka_instrumenty import poglos
    w = np.zeros((N + R, 2)); such = np.zeros(N + R)
    for i, f in enumerate(S.REKAWICE):
        if i < 7: kto, p, a, b, c, dl, nuta, gar, chr_, db, st = HUSS[i]; y, k = huss(kto, p, a, b, c, dl, nuta, gar, chr_); y = na_strony(y, st)
        else:  # wszyscy razem, każdy z innej strony i o włos kiedy indziej
            db, k, y = RAZEM_DB, int(0.06 * R), np.zeros((int(0.6 * R), 2)); r = np.random.default_rng(3)
            for j, (kto, p, a, b, c, nuta) in enumerate(RAZEM): z, kz = huss(kto, p, a, b, c, 0.15, nuta, HUSS[j][7], HUSS[j][8], 0.17); q = k - kz + int(r.uniform(0, 0.012) * R) * (j < 6); z = na_strony(z * (1.0 if j < 6 else 1.25), -0.8 + 1.6 * j / 6 if j < 6 else 0.0); z = z[max(0, -q):]; q = max(0, q); y[q:q + len(z)] += z[:len(y) - q]
        y = y * 10 ** (db / 20) / np.sqrt((pasmo(y)[k:k + P(6)] ** 2).mean()); a0 = P(f) - k; such[a0:a0 + len(y)] += np.abs(y).max(1); s = np.concatenate([y, np.zeros((int(0.9 * R), 2))]); s = s + poglos(s, 0.10 if i < 7 else 0.22, 0.7 if i < 7 else 1.3); n = P(8 if i < 7 else 14); s = s[:n + k]; s[-P(3):] *= np.linspace(1, 0, P(3))[:, None]; w[a0:a0 + len(s)] += s
    return w[:N], such[:N]


def stlum(x, hz=620):  # przez warstwę włóczki
    return W.eq(sosfilt(butter(4, hz, "low", fs=R, output="sos"), x), (180, 420, 5))


def skladaj():
    from muzyka_instrumenty import poglos
    wy = np.zeros((N, 2)); J = {}; T = {}

    def wloz(x, f, strona=0.0, sala=(0, 1), id=None):
        if id: T.setdefault(id, np.zeros(N)); q = x if x.ndim == 1 else np.abs(x).max(1); q = q[:N - P(f)]; T[id][P(f):P(f) + len(q)] += q
        s = na_strony(x, strona) if x.ndim == 1 else x
        if sala[0]: s = np.concatenate([s, np.zeros((int(sala[1] * R), 2))]); s = s + poglos(s, *sala)
        p = P(f); s = s[:N - p]; wy[p:p + len(s)] += s

    def dodatek(p, a, b, kto, f, do, db, ton=1.0, gardlo=1.0, chrypa=0.0, co=lambda x: x, strona=0.0, sala=(0.08, 1.0), id=None, wy_=0.03):  # kawałek podejścia (s) wciśnięty między klatki f i do; do=None: naturalna długość
        NAJW[0] = 1000 if kto in WYSOCY else 620; x = W.wez(p, False)[int(a * R):int(b * R)]; t = 1.0 if do is None else min(1.0, (do - f) / KL * R / len(x)); y = co(charakter(kto, W.psola(x, t, ton, gardlo, chrypa))); y = W.brzegi(y, 0.004, wy_); wloz(y * 10 ** ((db - W.glosno(y)) / 20), f, strona, sala, id)

    for i in WYBRANE:
        y, a, t = zagraj(i); wloz(y, a, WYBRANE[i]["strona"], WYBRANE[i]["sala"], i); print("%-5s %-9s %-10s od %.1f do %.1f, tempo × %.2f" % (i, WYBRANE[i]["p"], KTO[i], a, a + len(y) / R * KL, 1 / t), flush=True)
    for i in SMIECH: y, a = smiech(i); wloz(y, a, 0.0, SMIECH_DB[i][1], i)
    r = np.random.default_rng(5)
    for k, p in enumerate(TLUM):  # GOOOL: 24 osoby, każda trochę kiedy indziej i skądinąd
        NAJW[0] = 620; x = W.scisnij(W.wez(p), 0.2, 3); x = x * 10 ** ((-25.5 - W.glosno(x)) / 20); f = 896 + (0 if k < 3 else r.uniform(0, 3.5)); x = W.brzegi(x[:int((936 - f) / KL * R)], 0.01, 0.15); wloz(x, f, (-0.85 + 1.7 * k / (len(TLUM) - 1)) * (0.4 if k < 3 else 1), (0.35, 1.2), "g22")
    dodatki(dodatek)
    hu, T["g20"] = okrzyki()
    for i, x in T.items():  # usta: głośność klatka po klatce; pajęczyca, szary kot i reszta dodatków też tu są, chociaż sceny biorą tylko kwestie ze scenariusza
        e = np.array([math.sqrt((x[f * 1600:(f + 1) * 1600] ** 2).mean()) for f in range(S.N)]); k = np.nonzero(e > 0.03 * e.max())[0]; a, b = int(k[0]), int(k[-1]); q = next((q for q in S.GLOSY if q["id"] == i), None); J[i] = dict(kto=q["kto"] if q else DODATKI_KTO.get(i, "pajeczyca"), od=a, do=b, glosnosc=[round(float(v / e.max()), 3) for v in e[a:b + 1]])
        if q and (a < q["od"] - 2 or a > q["od"] + 3 or b > q["do"]): print("  UWAGA %s: głos %d–%d, w planie %d–%d" % (i, a, b, q["od"], q["do"]))
    return wy, hu, dict(sorted(J.items()))


DODATKI_KTO = dict(kichniecie="szary", kokon_goryl="goryl", kokon_golab="golab", kokon_kotek="kotek", ziewa="pajeczyca", are="pajeczyca", hyc="kotek", szloch="goryl")


def dodatki(d):  # drobne głosy, których nie ma na liście kwestii
    d("gma/007", 0.03, 0.62, "goryl", 254, 263.8, -27, 0.85, 0.82, 0.2, stlum, id="kokon_goryl")  # goryl protestuje w kokonie
    d("g09a/002", 0.24, 0.47, "golab", 288.6, 293, -23, 0.95, co=stlum, id="kokon_golab")  # „tsuka—” (zip) „—e”: kończy słowo w kokonie
    d("mka/001", 0.02, 0.60, "kotek", 424, 431.6, -25, 1.0, co=lambda x: stlum(x, 900), id="kokon_kotek")
    d("paz/007", 0.06, 0.52, "pajeczyca", 558, 571, -33, 0.9, id="ziewa", sala=(0.2, 1.2))
    d("aps/008", 0.80, 0.92, "szary", 616, 619.4, -22, 1.12, 1.08, id="kichniecie"); d("aps/008", 1.20, 1.36, "szary", 619.8, 623.2, -18, 1.12, 1.08, id="kichniecie"); d("aps/008", 1.405, 1.72, "szary", 624, 632, -12.5, 1.12, 1.08, id="kichniecie", sala=(0.15, 1.0))
    d("are/002", 0.01, 1.03, "pajeczyca", 909, 930, -15, 1.05, id="are", sala=(0.15, 1.2), wy_=0.01)
    d("mia/003", 0.02, 0.45, "kotek", 940.5, None, -17, 1.15, 1.05, id="hyc")
    d("gpb/002", 0.22, 1.72, "goryl", 1007.5, 1021, -21, 0.85, 0.82, 0.2, id="szloch", strona=0.45, sala=(0.15, 1.2))


def main(czasy=False):  # glosy.json steruje dziobem i ustami w gotowych klatkach, więc zmienia się tylko na wyraźne „czasy”
    wy, hu, J = skladaj(); os.makedirs(WY, exist_ok=True); print("szczyt głosów %.2f, okrzyków %.2f" % (np.abs(wy).max(), np.abs(hu).max())); np.save(os.path.join(WY, "glosy_surowe.npy"), wy.astype(np.float32)); np.save(os.path.join(WY, "huss_surowe.npy"), hu.astype(np.float32)); p = os.path.join(WY, "glosy.json")
    if czasy or not os.path.exists(p): json.dump(J, open(p, "w", encoding="utf-8"), ensure_ascii=False, indent=1)


W.PISOWNIA = dict(g01=["誰もが一人だと思っていた", "誰もがひとりだと思っていた"], g02=["違う"], g03=["パパを迎えに来た"], g04=["おーほほほ", "オーホホホ"], g05=["王冠は頂くわ", "王冠はいただくわ"], g06=["第二話", "第2話"], g07=["うおー!", "ウオー!"], g08=["あらあら"], g09=["つか", "使え"], g10=["赤と青"], g11=["にゃ", "ニャー"], g12=["まあ、素敵", "まあ素敵"], g13=["あとは僕に任せて", "後は僕に任せて"],
                  g14=["パワー2", "パワーツー"], g15=["えいっ!", "えい!"], g16=["小さな羽ばたきが"], g17=["嵐になる"], g18=["え?"], g19=["胡蝶乱舞", "湖蝶乱舞"], g20=["ハスハスハス"], g21=["ちょ、待っ", "ちょっと待って"], g22=["ゴール!", "ゴーール!"], g23=["息子よ!", "息子よー!"], g24=["お前が王だ"], g25=["べ、別にあんたのためじゃないわ", "別にあんたのためじゃないわ"], g26=["ふんっ!", "ふん!"], g27=["あと4匹", "あと四匹"])
W.Sluch = functools.partial(W.Sluch, 4)

if __name__ == "__main__":
    {"generuj": lambda: W.generuj(sys.argv[2:] or list(ROLE), 8, [W.Mowca(4)]), "sprawdz": lambda: W.sprawdz(*sys.argv[2:3]), "czasy": lambda: main(True)}.get("".join(sys.argv[1:2]), main)()
