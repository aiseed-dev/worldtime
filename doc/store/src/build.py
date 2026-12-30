#!/usr/bin/env python3
"""Google Play 用の画像を作る。  使い方: python3 doc/store/src/build.py
実機の画面(src/shots/)に見出しと背景を付け、Chrome で PNG にする。"""
import pathlib, subprocess, tempfile
SRC = pathlib.Path(__file__).resolve().parent
OUT = SRC.parent

# 名前, 見出し, 説明, 画面, 空の色(上, 下), 文字色
SHOTS = [
    ('01_clock', '世界の時刻を、<br>ひと目で', 'お気に入りの都市を並べて表示', 'clock', '#2b4c8c', '#f2a07b', '#fff'),
    ('02_calc', 'スライドするだけで<br>時差計算', '5つの都市の時刻が、いっしょに動く', 'calc', '#2f7fc4', '#bfe0f2', '#fff'),
    ('03_widget', 'ホーム画面に、<br>あの街の時刻', '都市ごとに置けるウィジェット', None, '#1e88d8', '#a9dcf7', '#fff'),
    ('04_reminder', '約束の時刻を、<br>相手の街の時刻でも', 'リマインダーで通知', 'reminders', '#1976c9', '#d5ecf5', '#fff'),
    ('05_table', '連絡しやすい時間が<br>わかる早見表', '仕事の時間と夜中を色分け', 'table', '#3a6fb0', '#f6cf9a', '#fff'),
    ('06_dst', 'サマータイムの<br>切り替え日も', '数年先まで一覧で確認', 'dst', '#4a4f96', '#ef8f6d', '#fff'),
    ('07_sun', '日の出と月の形も、<br>街ごとに', '日の出・日の入り、月齢、今後の月相', 'sun', '#272f66', '#8a6aa8', '#fff'),
    ('08_search', 'ひらがなで、<br>すぐ見つかる', '都市名・国名・英語・音声でも検索', 'search', '#10183a', '#34508c', '#fff'),
]
BASE = '''<!doctype html><meta charset=utf-8><style>
*{margin:0;box-sizing:border-box} body{font-family:"Noto Sans CJK JP",sans-serif;overflow:hidden}
.p{position:relative;width:1080px;height:1920px;overflow:hidden}
h1{position:absolute;top:96px;left:72px;right:60px;font-size:88px;line-height:1.24;font-weight:700;letter-spacing:-1px}
p{position:absolute;top:338px;left:76px;font-size:40px;font-weight:400;opacity:.95}
.s{position:absolute;left:72px;top:452px;width:936px;height:1500px;border-radius:44px 44px 0 0;overflow:hidden;
box-shadow:0 24px 80px rgba(10,20,50,.38);background:#fff} .s img{width:100%;display:block}
.w{position:absolute;overflow:hidden;box-shadow:0 26px 70px rgba(10,30,80,.4)} .w img{width:100%;height:100%;display:block}
</style>'''
def shot(t, d, img, a, b, c):
    if img:
        body = f'<div class=s><img src="shots/{img}.png"></div>'
    else:
        body = ('<div class=w style="left:72px;top:560px;width:812px;height:550px;border-radius:167px"><img src="shots/w_ny.png"></div>'
                '<div class=w style="left:196px;top:1200px;width:812px;height:550px;border-radius:167px"><img src="shots/w_la.png"></div>')
    return f'{BASE}<div class=p style="background:linear-gradient({a},{b});color:{c}"><h1>{t}</h1><p>{d}</p>{body}</div>'

# 同じ瞬間の 4 都市。帯の色は、その街の空
STRIPS = [('ホノルル', '01:10', '#0b1233', '#1d2a5e'), ('ニューヨーク', '06:10', '#3b4a8c', '#f0a07e'),
          ('カラチ', '16:10', '#2b7fcf', '#d9964f'), ('東京', '20:10', '#141b45', '#4a3f7d')]
def feature(w=1024, h=500):
    k = h / 500
    s = ''.join(f'<div style="flex:1;background:linear-gradient({a},{b});position:relative;color:#fff">'
                f'<div style="position:absolute;left:{26*k}px;bottom:{30*k}px"><div style="font-size:{24*k}px">{n}</div>'
                f'<div style="font-size:{68*k}px;line-height:1.1;font-weight:300;font-variant-numeric:tabular-nums;letter-spacing:-1px">{t}</div></div></div>'
                for n, t, a, b in STRIPS)
    return (f'{BASE}<div style="width:{w}px;height:{h}px;display:flex;position:relative">{s}'
            f'<div style="position:absolute;left:{26*k}px;top:{34*k}px;color:#fff">'
            f'<img src="shots/icon.png" style="display:block;width:{84*k}px;border-radius:{18*k}px">'
            f'<div style="font-size:{50*k}px;font-weight:700;line-height:1.2;margin-top:{16*k}px">世界時計</div>'
            f'<div style="font-size:{20*k}px;margin-top:{4*k}px">いま、あの街は何時？</div></div></div>')

def render(html, out, w, h):
    f = SRC / f'_{out.stem}.html'; f.write_text(html, encoding='utf-8')
    with tempfile.TemporaryDirectory() as prof:
        subprocess.run(['google-chrome', '--headless=new', '--disable-gpu', '--hide-scrollbars', '--force-device-scale-factor=1',
                        f'--user-data-dir={prof}', f'--window-size={w},{h}', f'--screenshot={out}', f.as_uri()],
                       check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=60)
    f.unlink()

if __name__ == '__main__':
    from concurrent.futures import ThreadPoolExecutor
    with ThreadPoolExecutor(3) as ex:
        j = [ex.submit(render, shot(*r[1:]), OUT / f'phone_{r[0]}.png', 1080, 1920) for r in SHOTS]
        j.append(ex.submit(render, feature(), OUT / 'feature_graphic.png', 1024, 500))
        for x in j: x.result()
