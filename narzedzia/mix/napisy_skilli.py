# -*- coding: utf-8 -*-
"""Napisy na planszę starcia: cztery znaki, kana i dwa słowa nazwy → NapisyAtaku.luau albo NapisyObrony.luau w folderze skilla.

python -B narzedzia/mix/napisy_skilli.py <ReggaeOne-Regular.ttf> [id …]      (potrzebne: fonttools, shapely>=2.1, najlepiej w osobnym venv)
Font Reggae One, licencja SIL OFL 1.1: github.com/google/fonts/tree/main/ofl/reggaeone
Skille sprzed 26.12.2026 mają napisy z szkiców w swiat/ i nie są tu przebudowywane. Nowy skill: dopisz wiersz w SKILLE.
"""
import os, sys
import shapely
from fontTools.pens.basePen import BasePen
from fontTools.ttLib import TTFont
from shapely import affinity
from shapely.geometry import Polygon
from shapely.ops import unary_union

POJ = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))), "zrodla", "pojedynek")
SKILLE = {  # id: (folder, znaki, czytanie angielskiej nazwy, słowo 1, słowo 2)
    "lod": ("Ataki", "氷河彗星", "フロスト・コメット", "FROST", "COMET"),
    "grom": ("Ataki", "雷虎跳撃", "サンダー・パウンス", "THUNDER", "POUNCE"),
    "pryzmat": ("Ataki", "虹晶突破", "プリズム・オーバードライブ", "PRISM", "OVERDRIVE"),
    "feniks": ("Ataki", "不死鳳凰", "フェニックス・フレア", "PHOENIX", "FLARE"),
    "lew": ("Ataki", "獅子新星", "スーパーノヴァ・ライオン", "SUPERNOVA", "LION"),
    "otchlan": ("Ataki", "星海鯨跳", "アビス・ブレイカー", "ABYSS", "BREAKER"),  # morze gwiazd, skok wieloryba
    "paszcza": ("Obrony", "溶岩獣口", "マグマ・モウ", "MAGMA", "MAW"),
    "dziura": ("Obrony", "事象地平", "イベント・ホライズン", "EVENT", "HORIZON"),
    "kraken": ("Ataki", "深海魔手", "クラーケン・クラッシュ", "KRAKEN", "CRUSH"),
    "wir": ("Ataki", "旋風螺旋", "タイフーン・ドリル", "TYPHOON", "DRILL"),
    "cien": ("Ataki", "影猫乱舞", "シャドウ・スウォーム", "SHADOW", "SWARM"),
    "pixel": ("Ataki", "画素崩壊", "グリッチ・ブレイク", "GLITCH", "BREAK"),
    "pociag": ("Ataki", "超速列車", "バレット・エクスプレス", "BULLET", "EXPRESS"),
    "mech": ("Ataki", "鋼鉄巨猫", "メカ・ミャオ", "MECHA", "MEOW"),
    "ksiezyc": ("Ataki", "月落咆哮", "ムーンフォール・ハウル", "MOONFALL", "HOWL"),
    "rydwan": ("Ataki", "太陽戦車", "ソーラー・チャリオット", "SOLAR", "CHARIOT"),
    "lotos": ("Ataki", "静寂白蓮", "サイレント・ロータス", "SILENT", "LOTUS"),
    "geneza": ("Ataki", "天地創造", "ジェネシス・ポー", "GENESIS", "PAW"),
    "lawina": ("Obrony", "雪崩雪男", "アバランチ・イエティ", "AVALANCHE", "YETI"),
    "ronin": ("Obrony", "電光浪人", "ネオン・ローニン", "NEON", "RONIN"),
    "wrota": ("Obrony", "黄金天門", "ゴールデン・ゲーツ", "GOLDEN", "GATES"),
    "karty": ("Ataki", "道化札舞", "ジョーカーズ・トリック", "JOKER'S", "TRICK"),
    "lustro": ("Ataki", "鏡界迷宮", "ミラー・メイズ", "MIRROR", "MAZE"),
    "szachy": ("Ataki", "王手一撃", "ロイヤル・チェックメイト", "ROYAL", "CHECKMATE"),
    "poludnie": ("Ataki", "正午決闘", "ハイ・ヌーン", "HIGH", "NOON"),
    "duchy": ("Ataki", "百鬼夜行", "ファントム・パレード", "PHANTOM", "PARADE"),
    "smoki": ("Ataki", "双龍昇天", "ツイン・ドラゴンズ", "TWIN", "DRAGONS"),
    "sen": ("Ataki", "夢幻無限", "インフィニット・ドリーム", "INFINITE", "DREAM"),
    "final": ("Ataki", "最終之章", "ファイナル・チャプター", "FINAL", "CHAPTER"),
    "skrzydla": ("Ataki", "胡蝶乱舞", "バタフライ・エフェクト", "BUTTERFLY", "EFFECT"),  # motyle w dzikim tańcu
    "midas": ("Ataki", "黄金肉球", "マイダス・ポー", "MIDAS", "PAW"),  # złota opuszka; na banerze w pełnym zapisie: 黄金の肉球
    "bracia": ("Ataki", "運命赤糸", "レッド・スレッド", "RED", "THREAD"),  # czerwona nitka przeznaczenia
    "rozdymka": ("Ataki", "巨大河豚", "パファーフィッシュ・パニック", "PUFFERFISH", "PANIC"),  # olbrzymia rozdymka
    "mlot": ("Ataki", "溶岩鉄槌", "マグマ・ハンマー", "MAGMA", "HAMMER"),  # żelazny młot z lawy
    "ufo": ("Ataki", "円盤襲来", "ユーフォー・インベージョン", "UFO", "INVASION"),  # nadlatują spodki
    "planety": ("Ataki", "惑星直列", "サターン・スリングショット", "SATURN", "SLINGSHOT"),  # planety ustawione w rzędzie
    "dynia": ("Obrony", "南瓜死神", "パンプキン・リーパー", "PUMPKIN", "REAPER"),
    "dzwon": ("Obrony", "梵鐘守護", "テンプル・ベルキーパー", "TEMPLE", "BELLKEEPER"),
}


class Pioro(BasePen):
    def __init__(self, zestaw):
        super().__init__(zestaw)
        self.k = []

    def _moveTo(self, p):
        self.k.append([p])

    def _lineTo(self, p):
        self.k[-1].append(p)

    def _curveToOne(self, a, b, c):
        p = self.k[-1][-1]
        for i in range(1, 9):
            t = i / 8
            q = 1 - t
            self.k[-1].append(tuple(q**3 * p[j] + 3 * q * q * t * a[j] + 3 * q * t * t * b[j] + t**3 * c[j] for j in (0, 1)))

    def _closePath(self):
        pass


def znak(zestaw, mapa, z):
    p = Pioro(zestaw)
    nazwa = mapa[ord(z)]
    zestaw[nazwa].draw(p)
    k = Polygon()
    for q in sorted((Polygon(x).buffer(0) for x in p.k if len(x) > 2), key=lambda x: -x.area):  # dziura leży w większym konturze
        k = k.symmetric_difference(q) if k.contains(q.representative_point()) else k.union(q)
    return k, zestaw[nazwa].width


def trojkaty(g):
    w, nr, t = [], {}, []
    for c in shapely.constrained_delaunay_triangles(g).geoms:
        r = []
        for x, y in list(shapely.geometry.polygon.orient(c).exterior.coords)[:3]:
            k = (round(x * 1000), round(y * 1000))
            if k not in nr:
                nr[k] = len(w) + 1
                w.append(k)
            r.append(nr[k])
        if len(set(r)) == 3:
            t.append(r)
    return w, t


def main():
    font = TTFont(sys.argv[1])
    zestaw, mapa, em = font.getGlyphSet(), font.getBestCmap(), font["head"].unitsPerEm
    for sk in sys.argv[2:] or SKILLE:
        folder, znaki, kana, n1, n2 = SKILLE[sk]
        out = ["-- Kontury napisów: font Reggae One (The Reggae Project Authors, SIL OFL 1.1). Robi je narzedzia/mix/napisy_skilli.py.",
               "-- Napis = { szer, warstwy }, warstwa = { x, y, … (w tysięcznych) } i { numery wierzchołków trójkątów }.", "return {"]
        lista = [("Z%d" % (i + 1), z, 0.0, (0.030, 0.075), 0) for i, z in enumerate(znaki)]
        lista += [("KANA", kana, 0.0, (0.055, 0.13), 0.02), ("N1", n1, 0.16, (0.050, 0.12), 0.05), ("N2", n2, 0.16, (0.050, 0.12), 0.05)]
        for nazwa, tekst, skos, obw, odst in lista:
            x, cz = 0.0, []
            for z in tekst:
                g, sz = znak(zestaw, mapa, z)
                cz.append(affinity.translate(g, x))
                x += sz + odst * em
            g = affinity.affine_transform(unary_union(cz), [1 / em, skos / em, 0, 1 / em, 0, 0])
            a, b, c, d = g.bounds
            g = affinity.translate(g, -(a + c) / 2, -(b + d) / 2).simplify(0.004)
            out.append("\t%s = { szer = %.3f, wys = %.3f, warstwy = {" % (nazwa, c - a, d - b))
            for w in (g, g.buffer(obw[0], quad_segs=2).simplify(0.004), g.buffer(obw[1], quad_segs=2, join_style="mitre", mitre_limit=1.6).simplify(0.006)):
                v, t = trojkaty(w)
                out.append("\t\t{ { %s }, { %s } }," % (",".join("%d,%d" % k for k in v), ",".join("%d,%d,%d" % tuple(k) for k in t)))
            out.append("\t} },")
        out.append("}")
        cel = os.path.join(POJ, folder, sk)
        os.makedirs(cel, exist_ok=True)
        p = os.path.join(cel, "NapisyAtaku.luau" if folder == "Ataki" else "NapisyObrony.luau")
        open(p, "w", encoding="utf-8", newline="\n").write("\n".join(out) + "\n")
        print(sk, znaki, os.path.getsize(p), "bajtów")


main()
