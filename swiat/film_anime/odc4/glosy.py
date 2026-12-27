# -*- coding: utf-8 -*-
"""Głosy odcinka 4 (japońskie, 46 kwestii). Te same narzędzia, wzory głosów i charakteryzacja co w ../odc3/glosy.py (wczytane stamtąd, nic nie jest skopiowane); tu są tylko kwestie, dwaj nowi aktorzy (komentator, sędzia) i wybór podejść.
PYTHONUTF8=1 python -B swiat/film_anime/odc4/glosy.py dlugosci             → słownik NAGRANE do scenariusza: ile klatek trwa każda kwestia
PYTHONUTF8=1 python -B swiat/film_anime/odc4/glosy.py                      → robocze/film_anime4/dzwiek/glosy_surowe.npy (czyta je dzwiek.py), w miejscach z aktualnego scenariusza
PYTHONUTF8=1 python -B swiat/film_anime/odc4/glosy.py czasy                → to samo i nowy glosy.json (kto, od, do, głośność klatka po klatce); uwaga: według niego ruszają się usta
PYTHONUTF8=1 python -B swiat/film_anime/odc4/glosy.py generuj [ile] [folder …] → brakujące podejścia do robocze/film_anime4/glosy_podejscia/"""
import importlib.util, math, os, shutil, sys
os.environ.update(ODC="4", OMP_NUM_THREADS="4", OPENBLAS_NUM_THREADS="4")
TU = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [os.path.dirname(TU)]
import odcinek as OD  # noqa: E402  (najpierw odcinek i scenariusz tego odcinka: narzędzia z odcinka 3 biorą potem te same)
import scenariusz as S  # noqa: E402
_p = importlib.util.spec_from_file_location("glosy_odc3", os.path.join(OD.WSP, "odc3", "glosy.py")); G = importlib.util.module_from_spec(_p); _p.loader.exec_module(G); os.environ["ODC"] = "4"
import numpy as np  # noqa: E402
from scipy.signal import butter, sosfilt  # noqa: E402
W, K, R, KL = G.W, G.K, G.R, G.KL
assert G.S is S and "film_anime4" in G.POD
if not os.path.isdir(os.path.join(G.POD, "wzory")): shutil.copytree(os.path.join(OD.DOM + "/../film_anime3/glosy_podejscia/wzory"), os.path.join(G.POD, "wzory"))

# ------------------------------------------------------------------ obsada: znani aktorzy z tych samych wzorów co w odcinku 3, dwaj nowi z przesłuchań (k1–k4 komentator, s1–s3 sędzia)
G.OPIS.update(k1="A very high-pitched, raspy, nasal man's voice, squawky like a cartoon duck, fast, loud and overexcited.", k2="A high tenor sports announcer's voice, hoarse from shouting, bright, sharp, fast and loud.",
              k3="A shrill, scratchy young man's voice, high register, nasal, breathless, explosive energy.", k4="A small cartoon character's voice, high, raspy, quacky, comic, hyperactive.",
              s1="A sleepy teenage boy's voice, mid register, flat, nasal and lazy, mumbling.", s2="A bored teenage boy's voice, mid-low register, monotone, breathy, half asleep.", s3="A bored young man's voice, mid-low register, flat, nasal and lazy.")
_U, _D, _P, _K, _G, _L, _B, _N, _Q, _S = ("wzory/" + k for k in ("urzednik", "dziewiatka", "pingwin", "kotek", "goryl", "dama", "golab", "narrator", "komentator", "sedzia"))
_KT, _KG = "さあ、始まりました！　王者、たったひとりで九人だーっ！　信じられませーん！", "A crazy, overexcited sports commentator screams into his microphone during the match of his life. Very fast, hoarse, out of breath."
_ST, _SG = "……ハンド。……ハンド。……ゴール。……以上です。", "A sleepy teenager works as a referee and could not care less. Flat, mumbled, bored, zero emotion."
G.ROLE.clear(); G.ROLE.update({  # folder: (kwestia z uwagami dla aktora, opis gry, głos: nazwa z OPIS albo wzór „folder/numer”, najwyżej tyle odcinków po 40 ms)
    **{k: (_KT, _KG, k, 190) for k in ("k1", "k2", "k3", "k4")}, **{k: (_ST, _SG, k, 150) for k in ("s1", "s2", "s3")},
    # mały
    "g01a": ("[surprised, hushed]えっ……<soft>ひとり？</soft>", "A tiny child whispers to his big brother, honestly surprised. Small, hushed, close to the microphone, rising at the end.", _P, 30),
    "g01b": ("[astonished, puzzled]えっ……ひとり？", "A tiny child expected a whole team and sees just one opponent. Sincere, puzzled, cute, quiet, rising at the end.", _P, 30),
    "g19a": ("[thinking, then excited]じゃあ……一歩手前まで、つれてって！", "A tiny child gets an idea in the middle of the sentence and is glowing with hope by the end. Starts slow and quiet, ends bright and happy.", _P, 58),
    "g19b": ("[hesitant, quiet]じゃあ……[bright, excited]<emphasis>一歩手前まで、つれてって！</emphasis>", "A tiny child gets an idea in the middle of the sentence and is glowing with hope by the end.", _P, 58),
    "g21a": ("[amazed, delighted]……ゆきだ！", "A tiny penguin child sees the first snowflake. Breathless wonder, pure joy, bright.", _P, 28), "g21b": ("[gasp of wonder]……<emphasis>ゆきだぁ！</emphasis>", "A tiny penguin child sees the first snowflake. Breathless wonder, pure joy, bright.", _P, 28),
    "g40a": ("[bright, happy, inviting]席、あいてるよ！", "A tiny child invites someone lonely to join the team. Bright, warm, proud, sincere.", _P, 34), "g40b": ("[warm, smiling, inviting]席は、あいてるよ！", "A tiny child invites someone lonely to join the team. Warm, proud, sincere.", _P, 36),
    "g42a": ("[plain, warm]だれも、おいてかないよ。", "A tiny child says the most obvious thing in the world with a smile. Light, warm, simple, sincere.", _P, 42), "g42b": ("[gentle, smiling]だれも……おいてかないよ。", "A tiny child comforts someone big with the most obvious thing in the world. Soft, warm, simple.", _P, 46),
    # Dziewiątka: aksamit, a od g38 pierwszy raz bez niego
    "g02a": ("[velvety, smiling]……数えなおせ。", "An elegant, slightly sleepy champion corrects a child with a hidden smile. Smooth, soft, unhurried, never loud.", _D, 38),
    "g13a": ("[polite, almost compassionate]君はいつも、あと一歩だ。", "An elegant, slightly sleepy champion bends down to a child and says something true that hurts. Smooth, soft, kind, without malice.", _D, 48),
    "g13b": ("[gentle, quiet, sympathetic]<soft>君は、いつも……あと一歩だ。</soft>", "An elegant, slightly sleepy champion bends down to a child and says something true that hurts. Smooth, soft, kind, without malice.", _D, 54),
    "g13c": ("[polite, kind, clear]君はいつも、あと、いっぽだ。", "An elegant, slightly sleepy champion bends down to a child and says something true that hurts. Smooth, kind, every word clear to the very end.", _D, 54),
    "g13d": ("[gentle, sympathetic]君は、いつも、<emphasis>あと一歩</emphasis>だ。", "An elegant, slightly sleepy champion bends down to a child and says something true that hurts. Smooth, kind, every word clear to the very end.", _D, 54),
    "g23a": ("[inviting, nostalgic]ひとりで来い。……昔のように。", "An elegant, slightly sleepy champion invites his old friend to a duel and secretly misses the old days. Smooth, soft, longing.", _D, 64),
    "g46a": ("[calm, lazy, certain]閉じろ。……九尾の門。", "An elegant, slightly sleepy champion quietly names his unbeatable defence. Almost lazy, smooth, low, absolutely certain, never loud.", _D, 60),
    "g46b": ("[low, velvety, commanding]閉じろ。……<emphasis>九尾の、もん。</emphasis>", "An elegant champion raises one paw and gives a quiet order that nobody has ever broken. Smooth, low, slow, dangerous, every word clear.", _D, 64),
    "g46c": ("[quiet, commanding]とじろ。……きゅうびの、もん。", "An elegant champion raises one paw and gives a quiet order that nobody has ever broken. Smooth, low, unhurried, every word clear to the very end.", _D, 64),
    "g25a": ("[happy, quiet]そうだ。……それが、君だ。", "An elegant champion has just been beaten and is happy about it, because his old friend is back. Smooth, warm, satisfied.", _D, 50),
    "g32a": ("[calm, certain]撃て。……君は、いつも撃つ。", "An elegant champion knows his old friend better than anyone. Smooth, quiet, certain, unhurried.", _D, 56),
    "g38a": ("[quiet, honest, puzzled]……なぜ、渡した。", "A proud champion drops his mask and simply asks. Quiet, low, tired, honest, no charm at all.", _D, 42),
    "g41a": ("[tiny, fragile]<soft>……置いて、いかないのか。</soft>", "A proud champion suddenly sounds like a small, abandoned child. Very quiet, fragile, slow, voice almost breaking.", _D, 54),
    "g41b": ("[small, vulnerable, hushed]……おいて……いかないのか。", "A proud champion suddenly sounds like a small, abandoned child. Very quiet, fragile, slow, close to the microphone.", _D, 58),
    "g43a": ("[embarrassed, looking away]……尻尾が、勝手に。", "A proud champion is caught doing something cute and blames his tail. Quiet, stiff, embarrassed, trying to stay dignified.", _D, 46),
    # kotek: mało słów, każde waży
    "g20a": ("[quiet, determined]……全員で、運ぶぞ。", "A cool young man of few words stands up and decides for the whole team. Quiet, low, firm, warm underneath.", _K, 46),
    "g26a": ("[quiet, thoughtful]一対一じゃ……終わらない。", "A cool young man looks at the scoreboard and slowly understands something. Quiet, low, slow.", _K, 56),
    "g33a": ("[quiet, smiling]……ひとりの時はな。", "A cool young man answers his old rival with a smile in his voice. Quiet, low, warm, relaxed.", _K, 42), "g33b": ("[soft, amused]<soft>……ひとりの時は、な。</soft>", "A cool young man answers his old rival with a smile in his voice. Quiet, low, warm, relaxed.", _K, 46),
    "g34a": ("[soft, warm, encouraging]<soft>あと、一歩だ。</soft>", "A cool young man tells a child that he is almost there. Quiet, warm, low, full of trust.", _K, 38), "g34b": ("[soft, warm, smiling]あと……一歩だ。", "A cool young man tells a child that he is almost there. Quiet, warm, low, full of trust.", _K, 42),
    "g39a": ("[plain, gentle]ふたりのほうが、楽しい。", "A cool young man says something simple and true in an ordinary voice. Quiet, low, relaxed, sincere.", _K, 46),
    # goryl
    "g03a": ("[stuttering, shocked]き、九人！？", "A huge, tough man counts on his fingers and runs out of fingers. Deep, shocked, stuttering, voice cracking at the end.", _G, 30),
    "g03d": ("[stuttering, shocked]きゅ、九人！？", "A huge, tough man counts on his fingers and runs out of fingers. Deep, shocked, stuttering, voice cracking at the end.", _G, 30), "g03e": ("[startled, stammering]きゅ、きゅうにん！？", "A huge, tough man counts on his fingers and runs out of fingers. Deep, startled, short stammer, then one clear shocked word.", _G, 32),
    "g03b": ("[shocked, stuttering]き、きゅうにん！？", "A huge, tough man counts on his fingers and runs out of fingers. Deep, shocked, clearly pronounced, rising at the end.", _G, 34), "g03c": ("[shocked, loud]<emphasis>きゅ、九人！？</emphasis>", "A huge, tough man counts on his fingers and runs out of fingers. Deep, loud, shocked, clearly pronounced, rising at the end.", _G, 34),
    "g09a": ("[proud, booming]<forceful>おれが、決める！</forceful>", "A huge, tough man beats his chest and charges forward. Booming, proud, heroic, a bit stupid.", _G, 36),
    "g14a": ("[proud, loud]<fast>次は、おれが決める！</fast>", "A huge, tough man beats his chest and swears that he will score next time. Booming, stubborn, quick.", _G, 38),
    "g27a": ("[straining, through clenched teeth]今度は……<forceful>動かねえ！</forceful>", "A huge, tough man holds back something enormous with all his strength. Deep, straining, growling, then a roar.", _G, 50),
    # Lady Eight
    "g07a": ("[triumphant, theatrical laugh]おーほほほ！　取りましたわ！", "A proud noble lady laughs like a diva and shows off her catch. Loud, high, theatrical, glorious.", _L, 54),
    "g15a": ("[haughty, interrupting]<fast>いいえ、わたくしですわ！</fast>", "A proud noble lady cuts into someone else's sentence. Sharp, haughty, quick, high.", _L, 40),
    "g30a": ("[triumphant, haughty]ボールには、触ってませんわ！", "A proud noble lady teases the referee because this time she broke no rule. High, theatrical, triumphant, quick.", _L, 50),
    "g44a": ("[teasing, haughty]まあ、素直じゃないこと。", "A proud noble lady remarks on someone else's pride and does not notice it is her own. Amused, haughty, elegant.", _L, 46),
    # gołąb
    "g06a": ("[dry, hushed, deadpan]<soft>……自分にしか、渡さない。</soft>", "A tough old coach mutters a diagnosis from the corner of his mouth. Dry, hushed, deadpan.", _B, 54), "g06b": ("[dry, low, deadpan]……自分にしか、渡さない。", "A tough old coach mutters a diagnosis from the corner of his mouth. Quiet, dry, deadpan.", _B, 54),
    "g16a": ("[quiet, flat, disappointed]「おれ」が、八人。……チームじゃない。", "A tough old coach closes his notebook and states a painful truth. Quiet, dry, flat, final.", _B, 66),
    "g31a": ("[dry, lecturing]九引く八は……一。", "A tough old coach does the sum on a board like a teacher and after a pause he almost smiles. Dry, low, calm.", _B, 50),
    # urzędnik
    "g10a": ("[deadpan, polite]……どうぞ、お通りください。", "A polite office clerk lets someone through as if he were at his counter. Soft, flat, courteous, unhurried.", _U, 50),
    "g17a": ("[deadpan, precise]一歩。……一歩。……また、一歩。", "A polite office clerk measures and notes the same result again and again; at the third one he starts to wonder. Soft, flat, precise.", _U, 66),
    "g18a": ("[stunned, breathless]<whisper>……いちども、外していません。</whisper>", "A man who has measured things all his life sees perfection for the first time. A slow, breathless, reverent whisper, very close to the microphone.", _U, 58),
    "g18b": ("[stunned, hushed]<soft>……いちども、外していません。</soft>", "A man who has measured things all his life sees perfection for the first time. Hushed, slow, reverent, very close to the microphone.", _U, 58),
    "g29a": ("[polite, flat]失礼します。……失礼します。", "A polite office clerk walks through a crowd as if it were a queue at the post office. Soft, flat, courteous, unstoppable.", _U, 64),
    "g35a": ("[whispering, precise]<whisper>……ぴったり、一歩。</whisper>", "A polite clerk reads his measuring tape while a whole stadium holds its breath. Slow, breathless, precise whisper.", _U, 42), "g35b": ("[hushed, precise]<soft>……ぴったり、一歩。</soft>", "A polite clerk reads his measuring tape while a whole stadium holds its breath. Hushed, slow, precise.", _U, 42),
    # narrator
    "g05a": ("[calm, quiet]第四話。", "A calm, quiet title call of a gentle anime episode. Low, warm, unhurried.", _N, 60),
    # komentator: wszystko trzy razy za mocno
    "g04a": ("[screaming sports commentary]<fast>王者、たったひとりで九人だーっ！</fast>", "An overexcited sports commentator screams into the microphone in one breath. Fast, hoarse, higher and higher.", _Q, 58),
    "g11a": ("[screaming]<forceful>ゴール！　ゼロ対一！</forceful>", "An overexcited sports commentator screams a goal and the score. Loud, hoarse, breathless.", _Q, 42),
    "g12a": ("[agonized groan]ああっ！　あと一歩！", "An overexcited sports commentator groans as if he had missed it himself. Loud, desperate, falling at the end.", _Q, 36),
    "g22a": ("[excited, energetic]後半戦！　ピッチは、まっしろ！", "An overexcited sports commentator opens the second half with fresh energy. Fast, loud, bright.", _Q, 52),
    "g24a": ("[screaming at the top of his lungs]<forceful>同点だーーっ！！</forceful>", "An overexcited sports commentator tears his throat out at the equalizer. One long, hoarse, ecstatic scream.", _Q, 34),
    "g28a": ("[panicking]<fast>残り、十秒！</fast>", "An overexcited sports commentator panics because time is running out. Fast, high, breathless.", _Q, 32),
    "g37a": ("[crying with joy, screaming]<forceful>二対一！！　二対一だーっ！！</forceful>", "An overexcited sports commentator sobs and screams at the winning goal. Hoarse, voice breaking, ecstatic.", _Q, 56),
    "g45a": ("[confident announcer]次の相手は……[shocked, squeaking]えっ、太陽が！？", "A sports commentator starts proudly and confidently, then sees something impossible and ends in a frightened squeak.", _Q, 60),
    # sędzia: „ハンド” i „ゴール” w jednym podejściu, żeby obojętność była naprawdę ta sama (g08 i g36 to kawałki tego samego nagrania)
    "g08a": ("[deadpan, sleepy, flat]ハンド。……ハンド。……ハンド。……ゴール。", "A sleepy teenage referee who could not care less makes the same call again and again in exactly the same dead voice. Flat, mumbled, zero emotion.", _S, 100),
})

# ------------------------------------------------------------------ wybrane podejścia i charakteryzacja
G.WYSOCY += ("komentator",)
G.SALA = dict(otwarcie=(0.05, 1.0), tytul4=(0.14, 1.4), mecz1=(0.05, 1.0), szatnia=(0.10, 0.7), snieg=(0.03, 0.8), niesiemy=(0.03, 0.8), podanie=(0.04, 0.9), wolne=(0.03, 0.8), cien4=(0.06, 1.2))  # pogłos miejsca: szatnia w kafelkach odbija, śnieg tłumi
_MA, _GO, _KA, _GB = dict(gardlo=1.06), dict(ton=0.84, gardlo=0.86), dict(gardlo=1.05), dict(ton=0.95)
G.WYBRANE.clear(); G.WYBRANE.update(
    g01=K("g01b/005", db=-16.5, **_MA), g02=K("g02a/005", db=-16.5), g03=K("g03e/005", db=-14, ton=0.90, gardlo=0.92), g04=K("g04a/004", db=-13, **_KA), g05=K("g05a/004", db=-17, ton=0.90, gardlo=0.95), g06=K("g06a/002", db=-17.5, pauzy=(0.22,), **_GB), g07=K("g07a/004", db=-14.5),
    g08=K(("g08a/005", 0.037, 0.430, 0, 0.45), ("g08a/005", 1.181, 1.556, 0, 0.45), ("g08a/005", 2.407, 2.777, 0, 0), db=-16.5, tempo=1.12), g09=K("g09a/007", db=-13.5, **_GO), g10=K("g10a/001", db=-16.5, pauzy=(0.30,)), g11=K("g11a/001", db=-13, pauzy=(0.22,), **_KA), g12=K("g12a/003", db=-13.5, pauzy=(0.16, None), **_KA),
    g13=K("g13d/007", db=-16.5), g14=K("g14a/007", db=-14, **_GO), g15=K("g15a/005", db=-14.5), g16=K("g16a/005", db=-17.5, pauzy=(0.55,), **_GB), g17=K("g17a/001", db=-16.5, pauzy=(0.17, 0.45, 0.17, 0.45, 0.17)), g18=K("g18a/003", db=-18, pauzy=(0.45,)), g19=K("g19b/007", db=-16, pauzy=(0.36, None), tempo=1.03, **_MA), g20=K("g20a/001", db=-16.5, pauzy=(0.28,)),
    g21=K("g21b/003", db=-16, tempo=1.06, **_MA), g22=K("g22a/004", db=-13.5, pauzy=(0.22, None), **_KA), g23=K("g23a/001", db=-16.5, pauzy=(0.50,)), g46=K("g46c/006", db=-15.5, pauzy=(0.50,)), g24=K("g24a/006", db=-12.5, **_KA), g25=K("g25a/002", db=-16.5, pauzy=(0.32,)), g26=K("g26a/005", db=-17, pauzy=(None, 0.45)), g27=K("g27a/006", db=-14, **_GO), g28=K("g28a/002", db=-13, **_KA),
    g29=K("g29a/003", db=-16.5, pauzy=(0.50,)), g30=K("g30a/006", db=-14.5), g31=K("g31a/004", db=-17, pauzy=(0.50,), **_GB), g32=K("g32a/001", db=-16.5, pauzy=(0.45,)), g33=K("g33b/001", db=-17, pauzy=(0.34,)), g34=K("g34b/005", db=-17, pauzy=(0.36, None)), g35=K("g35a/007", db=-18.5, pauzy=(None, 0.36, None)),
    g36=K(("g08a/005", 3.545, 3.930, 0, 0), db=-16.5, tempo=1.12), g37=K("g37a/006", db=-12.5, pauzy=(0.16,), **_KA), g38=K("g38a/005", db=-17), g39=K("g39a/005", db=-16.5, pauzy=(0.12,)), g40=K("g40a/003", db=-15.5, **_MA), g41=K("g41a/007", db=-19, pauzy=(0.42,)), g42=K("g42a/001", db=-16.5, **_MA), g43=K("g43a/007", db=-17.5), g44=K("g44a/003", db=-15.5, pauzy=(0.20,)), g45=K("g45a/008", db=-14, pauzy=(0.28, 0.22), **_KA))
_charakter = G.charakter


def charakter(kto, x):  # dwaj nowi; reszta dokładnie jak w odcinku 3
    if kto not in ("komentator", "sedzia"): return _charakter(kto, x)
    dol, prog, st, *pasma = dict(komentator=(190, 0.22, 2.6, (900, 2200, 2), (2600, 6500, 3)), sedzia=(80, 0.2, 2.5, (1500, 4500, 3)))[kto]
    x = sosfilt(butter(2, dol, "high", fs=R, output="sos"), x); return W.eq(W.scisnij(x / np.abs(x).max(), prog, st), *pasma)


G.charakter = charakter


def dlugosci():
    D = {i: math.ceil(len(G.zagraj(i)) / R * KL) for i in G.WYBRANE}; print("NAGRANE = dict(" + ", ".join("%s=%d" % q for q in D.items()) + ")"); print("razem %.1f s mowy, %d kwestii" % (sum(D.values()) / KL, len(D)))
    for i, d in D.items():
        if d > S.DL[i]: print("  %s: %d klatek, w scenariuszu %d" % (i, d, S.DL[i]))
    return D


if __name__ == "__main__":
    {"generuj": lambda: G.generuj(*sys.argv[2:]), "czasy": lambda: G.main(True), "dlugosci": dlugosci}.get("".join(sys.argv[1:2]), G.main)()
