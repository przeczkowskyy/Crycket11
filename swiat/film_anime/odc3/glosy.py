# -*- coding: utf-8 -*-
"""Głosy odcinka 3 (japońskie, 44 kwestie). To rozmowa: czas filmu liczy się z długości głosów, więc tu nic nie jest ściskane do okna. Narzędzia wspólne: ../glosy.py (aktor Irodori-TTS, zmiana wysokości i gardła, Whisper).
PYTHONUTF8=1 python -B swiat/film_anime/odc3/glosy.py dlugosci             → słownik DL do scenariusza: ile klatek trwa każda kwestia, od pierwszej do ostatniej słyszalnej chwili
PYTHONUTF8=1 python -B swiat/film_anime/odc3/glosy.py                      → robocze/film_anime3/dzwiek/glosy_surowe.npy (czyta je dzwiek.py), w miejscach z aktualnego scenariusza
PYTHONUTF8=1 python -B swiat/film_anime/odc3/glosy.py czasy                → to samo i nowy glosy.json (kto, od, do, głośność klatka po klatce); uwaga: według niego ruszają się usta
PYTHONUTF8=1 python -B swiat/film_anime/odc3/glosy.py generuj [ile] [folder …] → brakujące podejścia do robocze/film_anime3/glosy_podejscia/
PYTHONUTF8=1 python -B swiat/film_anime/odc3/glosy.py sprawdz [plik.wav]   → Whisper odczytuje, co słychać, i porównuje z „jp” ze scenariusza"""
import ctypes, functools, importlib.util, json, math, os, sys
os.environ.update(ODC="3", OMP_NUM_THREADS="4", OPENBLAS_NUM_THREADS="4")
if os.name == "nt": ctypes.windll.kernel32.SetPriorityClass(ctypes.c_void_p(-1), 0x4000)  # poniżej normalnego: komputer dzielimy z resztą ekipy
import numpy as np
from scipy.io import wavfile
from scipy.signal import butter, sosfilt
TU = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [os.path.dirname(TU)]
import odcinek as OD  # noqa: E402
import scenariusz as S  # noqa: E402
_p = importlib.util.spec_from_file_location("glosy_wspolne", os.path.join(OD.WSP, "glosy.py")); W = importlib.util.module_from_spec(_p); _p.loader.exec_module(W)
R, KL, N, P = W.R, W.KL, W.N, W.P
W.POD = POD = os.path.join(OD.DOM, "glosy_podejscia"); W.WY = WY = os.path.join(OD.DOM, "dzwiek")

# ------------------------------------------------------------------ obsada; wzory/<kto>.npy to głosy z odcinków 1 i 2 (dama: pajD/002) i dwa nowe, wybrane z przesłuchań (urzednik, dziewiatka)
OPIS = dict(mama="A warm, gentle adult woman's voice, medium register, soft, clear and motherly.",
            u1="A soft-spoken young man's voice, mid register, smooth, gentle and slightly breathy, flat and unhurried.", u2="A mild, quiet young man's voice, mid-low register, soft and round, sleepy, very calm and even.", u3="A gentle, polite young man's voice, light and soft, mid register, slightly nasal, monotone and slow.",
            d1="A velvety, elegant adult man's voice, mid-low register, smooth and silky, slightly breathy, languid.", d2="A refined young nobleman's voice, mid register, silky, airy and sleepy, with a soft low resonance.", d3="A smooth, charming man's voice, medium-low register, warm velvet texture, relaxed and unhurried.")
W.OPIS = OPIS
_U, _D = "wzory/urzednik", "wzory/dziewiatka"; _P, _K, _K2, _G, _L = "wzory/pingwin", "wzory/kotek", "wzory/kotek2", "wzory/goryl", "wzory/dama"
_UT, _UG = "次の方、どうぞ。こちらの書類に、お名前をお書きください。……規則ですので。", "A deadpan but extremely polite office clerk at a counter window. Soft, flat, unhurried, no emotion at all."
_DT, _DG = "久しぶりだな。ずいぶん、楽しそうじゃないか。……悪くない。", "An elegant, slightly sleepy champion speaks with a faint smile and never raises his voice. Smooth, unhurried, charming."
ROLE = {  # folder: (kwestia z uwagami dla aktora, opis gry, głos: nazwa z OPIS albo wzór „folder/numer”, najwyżej tyle odcinków po 40 ms)
    "urz1": (_UT, _UG, "u1", 250), "urz2": (_UT, _UG, "u2", 250), "urz3": (_UT, _UG, "u3", 250), "dzi1": (_DT, _DG, "d1", 230), "dzi2": (_DT, _DG, "d2", 230), "dzi3": (_DT, _DG, "d3", 230),
    # urzędnik: wszystko jednym spokojnym tonem; pęka dopiero w g38 i g39
    "g01a": ("[deadpan, flat]パワー、二。", "A polite office clerk reads a number off a machine. Soft, flat, unhurried, zero emotion.", _U, 60),
    "g03a": ("[deadpan, polite]百以上です。……次の方。", "A polite office clerk recites a rule, then calls the next person as if this one were already gone. Soft, flat, unhurried.", _U, 110),
    "g03b": ("[deadpan, polite]百以上、必要です。……次の方。", "A polite office clerk recites a rule, then calls the next person as if this one were already gone. Soft, flat, unhurried.", _U, 120),
    "g05a": ("[deadpan, polite]規則ですので。", "A polite office clerk ends the discussion. Soft, flat, completely final, no emotion.", _U, 60),
    "g09a": ("[matter-of-fact, polite]彼がいなければ、皆さん入れます。", "A polite office clerk states plain information without noticing how much it hurts. Soft, even, unhurried.", _U, 110),
    "g10a": ("[deadpan, polite]日没までに、どうぞ。", "A polite office clerk closes his window for the day. Soft, flat, unhurried.", _U, 80),
    "g16a": ("[hesitant, gentle, sad]……はい。", "A clerk who never hesitates hesitates for the first time. One small, quiet, warm, sorry word.", _U, 40),
    "g16b": ("[quiet breath, reluctant]……<soft>はい。</soft>", "A kind man has to give a painful answer to a child. Very soft, slow, sorry.", _U, 45),
    "g21a": ("[quiet, guilty]……もう、行かれました。", "A polite clerk gives bad news and cannot look anyone in the eye. Quiet, slow, sorry.", _U, 90),
    "g34a": ("[flat, reluctant]閉門です。", "A polite clerk announces closing time but does not want to. Soft, slow, a little heavy.", _U, 60),
    "g38a": ("[stunned, breathless]<whisper>……二じゃ、ない。</whisper>", "A man who is never surprised is stunned for the first time in his life. A slow, breathless whisper, very close to the microphone.", _U, 75),
    "g38b": ("[stunned, hushed]<soft>……二じゃ、ない。</soft>", "A man who is never surprised is stunned for the first time in his life. Hushed, slow, trembling, very close to the microphone.", _U, 75),
    "g39a": ("[shouting, overwhelmed with joy]<forceful>二倍だ！！</forceful>", "A shy, quiet man shouts for the first time in his life, astonished and overjoyed, with all his might, voice cracking.", _U, 50),
    "g39b": ("[excited yell]<forceful>にばいだーっ！！</forceful>", "A shy, quiet man suddenly yells at the top of his lungs, amazed, ecstatic, his voice breaking.", _U, 55),
    "g40a": ("[calm, gentle smile]合格です。", "A polite clerk is calm again, but this time he is smiling. Soft, warm, proud.", _U, 55),
    "g43a": ("[shy, hesitant, hopeful]あの……ディフェンダー、いりませんか。", "A shy, polite man asks for something for himself for the first time in his life. Quiet, nervous, hopeful.", _U, 130),
    "g44a": ("[calm, playful]次の方。", "A polite clerk looks straight at the viewer and calls them with a hidden smile. Soft, inviting.", _U, 50),
    # Dziewiątka: aksamit, nigdy głośniej
    "g11a": ("[amused, velvety]まだ、子守りか？……イレブン。", "An elegant, slightly sleepy champion greets his old teammate with a faint teasing smile. Smooth, unhurried, never loud.", _D, 120),
    "g13a": ("[sincere, almost warm]席は、空けてある。", "An elegant, slightly sleepy champion makes a sincere offer to an old friend. Smooth, soft, honest.", _D, 80),
    "g14a": ("[cool, offhand]……その二は、置いてこい。", "An elegant champion mentions in passing that some luggage should be left behind. Smooth, cool, bored, unhurried.", _D, 90),
    "g42a": ("[respectful, calm]初戦で会おう。……ふたりとも。", "An elegant champion says goodbye with real respect and, for the first time, counts the small one too. Smooth, unhurried, sincere.", _D, 130),
    # mały
    "g02a": ("[proud, bright, happy]うん！　二だよ！", "A tiny child is as proud as can be and the happiest in the world. Bright, bouncy, sincere.", _P, 60),
    "g04a": ("[hurried, pleading]待って！　ぼくも、チームなの！", "A tiny child pleads, sure that this must be a mistake. Fast, breathless, sincere, hopeful.", _P, 85),
    "g04b": ("[hurried, pleading]待って！　ぼくも、おなじチームなの！", "A tiny child pleads, sure that this must be a mistake. Fast, breathless, sincere, hopeful.", _P, 95),
    "g15a": ("[very quiet, secretive, worried]<soft>ぼくがいなかったら……みんな、入れる？</soft>", "A tiny child asks in a very small voice so that nobody else hears. Close to the microphone, brave, the answer matters terribly.", _P, 130),
    "g15b": ("[hushed, small, hopeful]ぼくが、いなかったら……みんな、はいれる？", "A tiny child asks a secret question in a hushed, small, trembling voice, very close to the microphone, afraid of the answer.", _P, 130),
    "g15c": ("[whispering]<whisper>ぼくがいなかったら……みんな、入れる？</whisper>", "A tiny child whispers a secret question, very close to the microphone, brave and worried.", _P, 130),
    "g17a": ("[tiny, quiet, hurt]……そっか。……[bright, smiling]<emphasis>よかった！</emphasis>", "A tiny child quietly understands something painful, stays silent, then puts on the biggest, brightest smile.", _P, 95),
    "g17b": ("[tiny, quiet, crestfallen]<soft>……そっか。</soft>", "A tiny child hears a painful answer. One very small, quiet, understanding 'oh'.", _P, 40),
    "g17c": ("[bright, cheerful, brave smile]よかったぁ！", "A tiny child smiles as brightly as possible so that nobody sees he is sad. Cheerful, warm, a little too bright.", _P, 45),
    "g23a": ("[sniffling, quiet, sad]……大会、始まっちゃうよ。", "A tiny child sits alone in the snow and does not turn around. Small, quiet, stuffy nose, trying to sound normal.", _P, 100),
    "g25a": ("[voice breaking, holding back tears]ぼく……ただの、二だよ。", "A tiny child admits the thing that hurts the most. Small, slow, trembling, voice breaking, but not crying.", _P, 100),
    "g25b": ("[small, trembling, sad]<soft>ぼく……ただの二だよ。</soft>", "A tiny child admits the thing that hurts the most. Very small, slow, honest, on the edge of tears.", _P, 100),
    "g29a": ("[innocent, curious, puzzled]でも、十一って……一が、ふたり並んでるよ？", "A tiny child notices something simple that the adult has never seen, and is honestly surprised. Light, natural, curious, rising at the end.", _P, 150),
    "g29b": ("[thinking aloud, then discovering]でも、じゅういちって……いちが、ふたり、ならんでるよ？", "A tiny child thinks aloud, sniffles, and discovers something wonderful and obvious. Soft, natural, sincere, rising at the end.", _P, 150),
    "g32a": ("[tearful, smiling, hopeful]……もう一回、言って？", "A tiny child laughs through tears and asks to hear it once more. Small, warm, trembling with happiness.", _P, 80),
    "g35a": ("[shouting from far away]<forceful>待ってーーっ！</forceful>", "A tiny child shouts from far away with all the air in his lungs. Long, bright, desperate, joyful.", _P, 60),
    # kotek: mało słów, każde waży
    "g22a": ("[curt, firm]落とし物だ。", "A cool young man of few words has just made up his mind. Short, dry, firm, low.", _K, 55), "g24a": ("[casual, quiet]忘れ物。", "A cool young man of few words acts as if nothing had happened. Quiet, short, gentle underneath.", _K, 45),
    "g26a": ("[quiet, distant, honest]俺は、十一番だった。", "A cool young man of few words looks at the mountains and tells his secret for the first time. Quiet, slow, low.", _K, 90),
    "g27a": ("[quiet, without pride]全部、勝った。", "A cool young man remembers his victories without any joy. Quiet, low, empty.", _K, 60),
    "g28a": ("[almost a whisper, lonely]<soft>……ひとりで。</soft>", "A cool young man admits how lonely he was. Almost a whisper, very close to the microphone, slow, low.", _K, 60),
    "g28b": ("[quiet, hollow]……ひとりで。", "A cool young man admits how lonely he was. Very quiet, close to the microphone, trailing off.", _K2, 60),
    "g30a": ("[calm, warm]一は、選手。", "A cool young man explains something important to a child. Calm, low, warm, unhurried.", _K, 65), "g30b": ("[calm, warm]一は、選手。", "A cool young man explains something important to a child. Calm, low, warm, unhurried.", _K2, 65),
    "g31a": ("[soft, certain, smiling]二は……チームだ。", "The most important sentence of his life: a cool young man tells a child that he belongs. Quiet, slow, certain, a smile in the voice.", _K, 85),
    "g31b": ("[soft, certain, smiling]二は……チームだ。", "The most important sentence of his life: a cool young man tells a child that he belongs. Quiet, slow, certain, a smile in the voice.", _K2, 85),
    "g31c": ("[tender, quiet]<soft>二は……</soft>チームだ。", "A big brother gently tells a child that he belongs. Low, warm, slow, very close to the microphone, completely sure.", _K2, 85),
    "g33a": ("[instant, flustered, curt]断る。", "A cool young man is embarrassed and refuses at once. Very short, dry, flustered.", _K, 35),
    "g37a": ("[calm, confident]ひとりで、とは、書いてない。", "A cool young man calmly points out what the rule never said. Low, relaxed, completely sure, with a hint of a smile.", _K, 105),
    "g37b": ("[calm, confident]「ひとりで」とは……書いてない。", "A cool young man calmly points out what the rule never said. Low, relaxed, completely sure, with a hint of a smile.", _K2, 105),
    # to samo żywiej: druga runda, krótszy czas podany aktorowi zamiast ściskania nagrania
    "g07c": ("[indignant, loud]<fast>おい！　おれに勝ったのは、その二だぞ！</fast>", "A huge, tough man is outraged on behalf of his little friend. Booming, passionate, quick, stumbling at the very end as he realizes what he just admitted.", _G, 68),
    "g07d": ("[indignant, loud]<fast>おい！　おれに勝ったのが、その二だぞ！</fast>", "A huge, tough man is outraged on behalf of his little friend. Booming, passionate, quick, stumbling at the very end as he realizes what he just admitted.", _G, 68),
    "g04c": ("[hurried, pleading]<fast>待って！　ぼくも、おなじチームなの！</fast>", "A tiny child pleads, sure that this must be a mistake. Fast, breathless, sincere, hopeful.", _P, 55), "g02b": ("[proud, bright, happy]<fast>うん！　二だよ！</fast>", "A tiny child is as proud as can be and the happiest in the world. Bright, bouncy, sincere.", _P, 30),
    "g35b": ("[shouting from far away]<forceful>待ってーっ！</forceful>", "A tiny child shouts from far away with all the air in his lungs. Bright, desperate, joyful.", _P, 32),
    "g08b": ("[embarrassed, muttering]わ、わたくしにも、ね……。", "A proud noble lady looks away and admits something embarrassing under her breath. Small, stiff, blushing.", _L, 46), "g15d": ("[very quiet, secretive, worried]<soft>ぼくがいなかったら……みんな、入れる？</soft>", "A tiny child asks in a very small voice so that nobody else hears. Close to the microphone, brave, the answer matters terribly.", _P, 70),
    "g18b": ("[passionate, from the chest]あいつ抜きなら、おれも出ねえ！", "A huge, tough man with a big heart beats his chest and makes a vow. Deep, loud, sincere, quick.", _G, 51), "g20b": ("[gentle, growing worry]あの子は……どこ？", "A gentle mother looks around for her little son and slowly starts to worry. Warm, soft, rising.", "mama", 43),
    "g25c": ("[voice breaking, holding back tears]ぼく……ただの二だよ。", "A tiny child admits the thing that hurts the most. Small, trembling, voice breaking, but not crying.", _P, 56), "g26b": ("[quiet, distant, honest]俺は、十一番だった。", "A cool young man of few words looks at the mountains and tells his secret for the first time. Quiet, low.", _K, 48),
    "g29c": ("[innocent, curious, puzzled]でも、十一って……一が、ふたり並んでるよ？", "A tiny child notices something simple that the adult has never seen, and is honestly surprised. Light, natural, curious, rising at the end.", _P, 89), "g30c": ("[calm, warm]一は、選手。", "A cool young man explains something important to a child. Calm, low, warm.", _K, 38),
    "g31d": ("[soft, certain, smiling]二は……チームだ。", "The most important sentence of his life: a cool young man tells a child that he belongs. Quiet, certain, a smile in the voice.", _K, 47), "g36b": ("[sobbing with joy, yelling]<forceful>遅いぞおーーっ！</forceful>", "A huge, tough man sobs with happiness and pretends to be angry. Loud, deep, voice breaking, long last vowel.", _G, 46),
    "g10b": ("[deadpan, polite]日没までに、どうぞ。", "A polite office clerk closes his window for the day. Soft, flat, brisk.", _U, 40),
    # sam wdech przed zdaniem (gra w ścieżce efektów, tuż przed kwestią)
    "wdk": ("[one quick quiet inhale, no voice]<whisper>すっ……</whisper>", "A young man takes one short, quiet breath in through his mouth just before he speaks. Only air, no voice.", _K, 12), "wdp": ("[one quick tiny inhale, no voice]<whisper>すっ……</whisper>", "A tiny child takes one short, quiet, shaky breath in just before speaking. Only air, no voice.", _P, 11), "wdu": ("[one quick quiet inhale, no voice]<whisper>すっ……</whisper>", "A quiet young man takes one short, soft breath in just before he speaks. Only air, no voice.", _U, 12),
    "g41b": ("[flustered, sleepy, defensive]<fast>べ、別に、徹夜なんてしてないわよ！</fast>", "A proud anime tsundere who has not slept all night denies it, blushing. Stuttering at the start, higher and higher, quick.", _L, 67),
    # reszta
    "g06a": ("[calm, quiet]第三話。", "A calm, quiet title call of a gentle anime episode. Low, warm, unhurried.", "wzory/narrator", 60),
    "g07a": ("[indignant, loud]おい！　おれに勝ったのが、その二だぞ！", "A huge, tough man is outraged on behalf of his little friend. Booming, passionate, stumbling at the very end as he realizes what he just admitted.", _G, 130),
    "g07b": ("[indignant, loud]おい！　おれに勝ったのは、その二だぞ！", "A huge, tough man is outraged on behalf of his little friend. Booming, passionate, stumbling at the very end as he realizes what he just admitted.", _G, 130),
    "g18a": ("[passionate, from the chest]<emphasis>あいつ抜きなら、おれも出ねえ！</emphasis>", "A huge, tough man with a big heart beats his chest and makes a vow. Deep, loud, sincere.", _G, 110),
    "g36a": ("[sobbing with joy, yelling]<forceful>遅いぞおーーっ！</forceful>", "A huge, tough man sobs with happiness and pretends to be angry. Loud, deep, voice breaking, long last vowel.", _G, 75),
    "g08a": ("[embarrassed, muttering]わ、わたくしにも……ね。", "A proud noble lady looks away and admits something embarrassing under her breath. Small, stiff, blushing.", _L, 85),
    "g19a": ("[reluctant, sincere]……同感だわ。", "A proud noble lady agrees with someone for once. Reluctant, quiet, honest.", _L, 65),
    "g41a": ("[flustered, sleepy, defensive]べ、別に、徹夜なんてしてないわよ！", "A proud anime tsundere who has not slept all night denies it, blushing. Stuttering at the start, higher and higher, hoarse from tiredness.", _L, 130),
    "g12a": ("[dry, hushed, deadpan]<soft>王者の、元エースだ。</soft>", "A tough old coach mutters a secret from the corner of his mouth. Dry, hushed, deadpan.", "wzory/golab", 85), "g12b": ("[dry, low, deadpan]王者の、元エースだ。", "A tough old coach mutters a secret from the corner of his mouth. Quiet, dry, deadpan.", "wzory/golab", 85),
    "g20a": ("[gentle, growing worry]あの子は……どこ？", "A gentle mother looks around for her little son and slowly starts to worry. Warm, soft, rising.", "mama", 75),
}
W.ROLE = ROLE


# ------------------------------------------------------------------ wybrane podejścia i charakteryzacja
NAJW = [620]  # najwyższy ton, jakiego szuka analiza wysokości: dama, mama i dziecko mówią wyżej niż reszta
_wys = W.wysokosc
W.wysokosc = lambda x, fmin=65, fmax=None, krok=0.005: _wys(x, fmin, fmax or NAJW[0], krok)
WYSOCY = ("pajeczyca", "pingwin", "mama")
SALA = dict(waga=(0.05, 0.7), druzyna=(0.05, 0.7), dziewiec=(0.06, 0.9), szalik=(0.04, 0.6), cisza=(0.05, 0.7), pagorek=(0.03, 0.8), wspomnienie=(0.30, 2.6), jedenascie=(0.03, 0.8), brama=(0.07, 1.0), waga2=(0.07, 1.0), zapisani=(0.06, 0.9), tytul3=(0.14, 1.4))  # pogłos miejsca: śnieg tłumi, pusty stadion niesie


def K(*p, db=-16, ton=1.0, gardlo=1.0, chrypa=0.0, sala=None, strona=0.0, pauzy=(), tempo=1.0, luz=False):
    """podejścia po kolei: „folder/numer” albo („folder/numer”, od, do, dB, cisza po nim) w sekundach; db: głośność (LUFS samej kwestii); pauzy: długości kolejnych przerw w środku (s, None: jak nagrane); tempo × tyle dłużej; sala: pogłos inny niż w tej scenie"""
    return dict(p=p, db=db, ton=ton, gardlo=gardlo, chrypa=chrypa, sala=sala, strona=strona, pauzy=pauzy, tempo=tempo, luz=luz)


WYBRANE = dict(
    g01=K("g01a/001", db=-16.5, pauzy=(0.24,)), g02=K("g02b/007", db=-15.5, gardlo=1.06, pauzy=(0.16,)), g03=K("g03a/002", db=-16.5, pauzy=(0.30,)), g04=K("g04c/007", db=-15, gardlo=1.06, pauzy=(0.18,)), g05=K("g05a/003", db=-16.5), g06=K("g06a/001", db=-17, ton=0.90, gardlo=0.95),
    g07=K("g07c/001", db=-14, ton=0.80, gardlo=0.85, pauzy=(0.28,)), g08=K("g08b/006", db=-17), g09=K("g09a/005", db=-16.5, pauzy=(0.16,), tempo=0.95), g10=K("g10b/005", db=-16.5), g11=K("g11a/001", db=-16, pauzy=(0.36,)), g12=K("g12a/005", db=-18, ton=0.95, pauzy=(0.12,)), g13=K("g13a/005", db=-16), g14=K("g14a/002", db=-16.5),
    g15=K("g15d/001", db=-18.5, gardlo=1.06, pauzy=(None, 0.42), tempo=0.96), g16=K("g16b/001", db=-18), g17=K(("g17a/007", 0.0, 0.60, -5, 0.40), ("g17c/001", 0.0, 0.92, 0, 0), db=-15.5, gardlo=1.06), g18=K("g18b/005", db=-14, ton=0.85, gardlo=0.86), g19=K("g19a/001", db=-16.5), g20=K("g20b/001", db=-16), g21=K("g21a/003", db=-17.5, pauzy=(0.25,)),
    g22=K("g22a/001", db=-16), g23=K("g23a/002", db=-18, gardlo=1.06), g24=K("g24a/004", db=-17), g25=K("g25a/008", db=-17.5, gardlo=1.06, pauzy=(None, 0.38), tempo=0.95), g26=K("g26b/004", db=-17), g27=K("g27a/002", db=-17), g28=K("g28a/005", db=-19), g29=K("g29c/007", db=-16.5, gardlo=1.06, pauzy=(None, None, 0.30), tempo=0.96), g30=K("g30c/002", db=-16.5), g31=K("g31d/003", db=-16.5, pauzy=(0.5,)),
    g32=K("g32a/003", db=-17, gardlo=1.06, pauzy=(0.12, 0.10, 0.12), tempo=0.97), g33=K("g33a/005", db=-16), g34=K("g34a/005", db=-16.5), g35=K("g35b/001", db=-15, gardlo=1.06), g36=K("g36b/006", db=-13.5, ton=0.85, gardlo=0.86), g37=K("g37a/002", db=-16, pauzy=(0.22,)), g38=K("g38a/006", db=-19, pauzy=(0.36,)), g39=K("g39b/005", db=-12.5), g40=K("g40a/006", db=-16),
    g41=K("g41b/007", db=-15), g42=K(("g42a/001", 0.10, 1.12, 0, 0.38), ("g42a/001", 1.80, 2.50, -2, 0), db=-16.5), g43=K("g43a/003", db=-17, pauzy=(0.37, 0.15), tempo=0.97), g44=K("g44a/002", db=-16.5))
KTO = {q["id"]: q["kto"] for q in S.GLOSY}


def przerwy(x, prog=0.035, najm=0.09):  # ciche miejsca w środku kwestii: [(od, do)] w próbkach
    e = np.sqrt(np.convolve(x ** 2, np.ones(480) / 480, "same")); d = np.diff(np.concatenate([[0], (e < prog * e.max()).astype(int), [0]])); return [(i, j) for i, j in zip(np.nonzero(d == 1)[0], np.nonzero(d == -1)[0]) if i > 0 and j < len(x) and j - i > najm * R]


def ustaw_pauzy(x, dl):  # kolejne przerwy dostają podaną długość; reszta kwestii bez zmian
    n = int(0.008 * R); schodzi, rosnie = np.linspace(1, 0, n), np.linspace(0, 1, n)
    for (i, j), d in reversed(list(zip(przerwy(x), dl))):
        if d is None: continue
        ile = int(d * R) - (j - i); a = (i + j) // 2 - max(0, -ile) // 2; b = a + max(0, -ile); lewy, prawy = x[:a].copy(), x[b:].copy(); lewy[-n:] *= schodzi; prawy[:n] *= rosnie; x = np.concatenate([lewy, np.zeros(max(0, ile)), prawy])
    return x


def charakter(kto, x):  # barwa postaci: znane z odcinków 1 i 2 bez zmian, nowe tutaj
    if kto in ("goryl", "narrator", "kotek", "pingwin", "golab"): return W.charakter(kto, x)
    dol, prog, st, *pasma = dict(pajeczyca=(170, 0.22, 2.2, (300, 800, 1.5), (2300, 7000, 4)), mama=(150, 0.22, 2.2, (2000, 5500, 3)), urzednik=(85, 0.22, 2.2, (140, 320, 1.5), (2200, 6000, 3)), dziewiatka=(65, 0.22, 2.4, (100, 240, 2.5), (2400, 6500, 3)))[kto]
    x = sosfilt(butter(2, dol, "high", fs=R, output="sos"), x); return W.eq(W.scisnij(x / np.abs(x).max(), prog, st), *pasma)


def lagodnie(kto, x):  # najważniejsze zdania (luz=True): bez ściskania, cicha sylaba zostaje cicha; tylko trochę ciepła i czytelności
    x = sosfilt(butter(2, 220 if kto == "pingwin" else 75, "high", fs=R, output="sos"), x); return W.eq(x, *dict(pingwin=((2500, 6000, 1.5),), kotek=((110, 260, 2.5), (2200, 5500, 2)))[kto])


def zagraj(i):  # → gotowa kwestia mono: od pierwszej do ostatniej słyszalnej chwili
    q = WYBRANE[i]; kto = KTO[i]; NAJW[0] = 1000 if kto in WYSOCY else 620; w = []
    for p in q["p"]:
        p, a, b, db, po = (p, None, None, 0, 0) if isinstance(p, str) else p; x = W.wez(p) if a is None else W.brzegi(W.wez(p, False)[int(a * R):int(b * R)], 0.004, 0.012); w += [x * 10 ** (db / 20) * (1 if len(q["p"]) == 1 else 10 ** ((-20 - W.glosno(x)) / 20)), np.zeros(int(po * R))]
    x = ustaw_pauzy(np.concatenate(w), q["pauzy"]); y = W.psola(x, q["tempo"], q["ton"], q["gardlo"], q["chrypa"]) if (q["tempo"], q["ton"], q["gardlo"], q["chrypa"]) != (1, 1, 1, 0) else x
    y = W.brzegi(W.tnij((lagodnie if q["luz"] else charakter)(kto, y), zapas=(0.004, 0.02)), 0.004, 0.02); return y * 10 ** ((q["db"] - W.glosno(y)) / 20)


def dlugosci():
    DL = {i: math.ceil(len(zagraj(i)) / R * KL) for i in WYBRANE}; print("DL = dict(" + ", ".join("%s=%d" % q for q in DL.items()) + ")"); print("razem %.1f s mowy, %d kwestii" % (sum(DL.values()) / KL, len(DL)))
    for i, d in DL.items():
        if d > S.DL[i]: print("  %s: %d klatek, w scenariuszu %d" % (i, d, S.DL[i]))
    return DL


# ------------------------------------------------------------------ kwestie na osi czasu
def na_strony(y, strona):
    return np.stack([y * min(1, 1 - strona), y * min(1, 1 + strona)], 1)


def skladaj():
    from muzyka_instrumenty import poglos
    wy = np.zeros((N, 2)); J = {}
    for q in S.GLOSY:
        i, f = q["id"], q["od"]; y = zagraj(i); s = na_strony(y, WYBRANE[i]["strona"]); sala = WYBRANE[i]["sala"] or SALA[S.gdzie(f)[0]]; s = np.concatenate([s, np.zeros((int(sala[1] * R), 2))]); s = s + poglos(s, *sala); p = P(f); s = s[:N - p]; wy[p:p + len(s)] += s; such = np.zeros(N); such[p:p + len(y)] = y[:N - p]
        e = np.array([math.sqrt((such[k * 1600:(k + 1) * 1600] ** 2).mean()) for k in range(S.N)]); k = np.nonzero(e > 0.02 * e.max())[0]; a, b = int(k[0]), int(k[-1]); J[i] = dict(kto=q["kto"], od=a, do=b, glosnosc=[round(float(v / e.max()), 3) for v in e[a:b + 1]])
        if len(y) > P(q["do"] - f): print("  UWAGA %s: głos trwa %.1f klatki, w scenariuszu %d" % (i, len(y) / R * KL, q["do"] - f))
    return wy, J


def main(czasy=False):  # glosy.json steruje ustami w gotowych klatkach, więc zmienia się tylko na wyraźne „czasy”
    wy, J = skladaj(); os.makedirs(WY, exist_ok=True); print("szczyt %.2f, kwestii %d" % (np.abs(wy).max(), len(J))); np.save(os.path.join(WY, "glosy_surowe.npy"), wy.astype(np.float32)); p = os.path.join(WY, "glosy.json")
    if czasy or not os.path.exists(p): json.dump(J, open(p, "w", encoding="utf-8"), ensure_ascii=False, indent=1)


W.PISOWNIA = PISOWNIA = dict(
    g01=["パワー2", "パワー、2", "パワー二"], g02=["うん、2だよ", "うん!2だよ!", "うん、二だよ"], g03=["100以上です。次の方", "100以上必要です。次の方", "100以上です次の方"], g04=["待って!僕もチームなの!", "待って、僕も同じチームなの", "待って!ぼくもチームなの!"], g05=["規則ですので"], g06=["第3話", "第三話"], g07=["おい!俺に勝ったのがその2だぞ!", "おい!俺に勝ったのはその2だぞ!", "おい、俺に勝ったのがその二だぞ"],
    g08=["わ、わたくしにもね", "わ、私にもね"], g09=["彼がいなければ皆さん入れます", "彼がいなければみなさん入れます"], g10=["日没までにどうぞ"], g11=["まだ子守か?イレブン", "まだ子守りか、イレブン"], g12=["王者の元エースだ"], g13=["席は空けてある", "席は開けてある"], g14=["その2は置いてこい", "その二は置いてこい"], g15=["僕がいなかったらみんな入れる?", "僕がいなかったら、みんな入れる?"], g16=["はい"],
    g17=["そっか。よかった", "そっか、良かった"], g18=["あいつ抜きなら俺も出ねえ!", "あいつ抜きなら俺も出ねぇ"], g19=["同感だわ"], g20=["あの子はどこ?", "あの子は、どこ?"], g21=["もう行かれました", "もういかれました"], g22=["落とし物だ"], g23=["大会、始まっちゃうよ", "大会始まっちゃうよ"], g24=["忘れ物"], g25=["僕、ただの2だよ", "僕ただの二だよ"], g26=["俺は11番だった"], g27=["全部勝った", "全部、勝った"], g28=["一人で", "ひとりで"],
    g29=["でも11って1が2人並んでるよ?", "でも、11って1がふたり並んでるよ"], g30=["1は選手", "一は選手"], g31=["2はチームだ", "二はチームだ"], g32=["もう1回言って?", "もう一回言って"], g33=["断る"], g34=["閉門です"], g35=["待って!", "待ってー!"], g36=["遅いぞ!", "遅いぞー!"], g37=["一人でとは書いてない", "ひとりでとは書いてない"], g38=["2じゃない", "二じゃない"], g39=["2倍だ!", "二倍だ"], g40=["合格です"],
    g41=["べ、別に徹夜なんてしてないわよ!", "別に徹夜なんてしてないわよ"], g42=["初戦で会おう。二人とも", "初戦で会おう。ふたりとも"], g43=["あの、ディフェンダーいりませんか?", "あの、ディフェンダー要りませんか"], g44=["次の方"])
W.Sluch = functools.partial(W.Sluch, 4)


def generuj(*a):
    ile = int(a[0]) if a and a[0].isdigit() else 6; W.generuj(list(a[1:] if a and a[0].isdigit() else a) or list(ROLE), ile, [W.Mowca(4)])


if __name__ == "__main__":
    {"generuj": lambda: generuj(*sys.argv[2:]), "sprawdz": lambda: W.sprawdz(*sys.argv[2:3]), "czasy": lambda: main(True), "dlugosci": dlugosci}.get("".join(sys.argv[1:2]), main)()
