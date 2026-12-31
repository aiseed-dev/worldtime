#!/usr/bin/env python3
"""App Store 用の画像を作る。  使い方: python3 doc/store/ios/src/build.py
シミュレーターで撮った画面(src/shots/)に見出しと背景を付け、Chrome で PNG にする。"""
import pathlib, subprocess, tempfile
from concurrent.futures import ThreadPoolExecutor

SRC = pathlib.Path(__file__).resolve().parent
OUT = SRC.parent
CHROME = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'

# 背景は、アプリのカードと同じ空の色（lib/core/theme/sky_colors.dart）
DAY = ('#1A64A8', '#2577B5')
DAWN = ('#35589C', '#A3563F')
NIGHT = ('#0B1233', '#18245A')

# 名前, 見出し, 画面, 空
IPHONE = [
    ('1_history', 'タイムゾーンが<br>わかる世界時計', 'history_tokyo', DAY),
    ('2_apia', '消えた1日も、<br>記録のとおりに', 'history_apia', NIGHT),
    ('3_dst', '夏時間の予定を、<br>3年先まで', 'dst', DAWN),
    ('4_clock', '夏時間と標準時を、<br>色で見分ける', 'clock', DAY),
    ('5_calc', '時差の計算は、<br>すべらせるだけ', 'calc', DAWN),
    ('6_widget', 'ホーム画面でも、<br>同じデータで', None, NIGHT),
]
IPAD = [
    ('1_history', 'タイムゾーンがわかる世界時計', 'history_tokyo', DAY),
    ('2_dst', '夏時間の予定を、3年先まで', 'dst', DAWN),
    ('3_clock', '夏時間と標準時を、色で見分ける', 'clock', DAY),
    ('4_calc', '時差の計算は、すべらせるだけ', 'calc', DAWN),
]
BASE = '''<!doctype html><meta charset=utf-8><style>*{margin:0;box-sizing:border-box}
body{font-family:"Hiragino Sans",sans-serif;overflow:hidden}
.p{position:relative;overflow:hidden;color:#fff;text-align:center}
h1{font-weight:700;line-height:1.3;letter-spacing:0}
.d{position:absolute;overflow:hidden;background:#000} .d img{display:block;width:100%}
.w{position:absolute;overflow:hidden;box-shadow:0 30px 90px rgba(0,0,0,.45)}
.w img{display:block}</style>'''


def page(w, h, sky, body):
    return f'{BASE}<div class=p style="width:{w}px;height:{h}px;background:linear-gradient({sky[0]},{sky[1]})">{body}</div>'


def device(src, left, top, width, bezel, radius):
    """画面を黒い枠に入れて置く。下は画像の端で切れる"""
    return (f'<div class=d style="left:{left}px;top:{top}px;width:{width}px;padding:{bezel}px;border-radius:{radius}px">'
            f'<img src="shots/{src}.png" style="border-radius:{radius - bezel}px"></div>')


def widget(src, left, top, size):
    """ウィジェットを置く（写真は、ホーム画面からその所だけを切り出したもの）"""
    return (f'<div class=w style="left:{left}px;top:{top}px;width:{size}px;height:{size}px;border-radius:{size * .165:.0f}px">'
            f'<img src="shots/{src}.png" style="width:100%"></div>')


def iphone(title, src, sky, w=1320, h=2868):
    head = f'<h1 style="font-size:122px;padding-top:180px">{title}</h1>'
    if src:
        return page(w, h, sky, head + device(f'iphone_{src}', 120, 640, 1080, 22, 172))
    return page(w, h, sky, head + widget('iphone_w1', 130, 760, 800) + widget('iphone_w2', 390, 1720, 800))


def ipad(title, src, sky, w=2752, h=2064):
    head = f'<h1 style="font-size:128px;padding-top:130px">{title}</h1>'
    return page(w, h, sky, head + device(f'ipad_{src}', 226, 420, 2300, 34, 84))


def render(html, out, w, h):
    f = SRC / f'_{out.stem}.html'
    f.write_text(html, encoding='utf-8')
    try:
        with tempfile.TemporaryDirectory() as prof:
            subprocess.run([CHROME, '--headless=new', '--disable-gpu', '--hide-scrollbars', '--force-device-scale-factor=1',
                            '--no-first-run', f'--user-data-dir={prof}', f'--window-size={w},{h}', f'--screenshot={out}',
                            f.as_uri()], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=60)
    finally:
        f.unlink()


if __name__ == '__main__':
    with ThreadPoolExecutor(3) as ex:
        jobs = [ex.submit(render, iphone(t, s, k), OUT / f'iphone_{n}.png', 1320, 2868) for n, t, s, k in IPHONE]
        jobs += [ex.submit(render, ipad(t, s, k), OUT / f'ipad_{n}.png', 2752, 2064) for n, t, s, k in IPAD]
        for j in jobs:
            j.result()
