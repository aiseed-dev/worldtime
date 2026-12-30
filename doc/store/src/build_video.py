#!/usr/bin/env python3
"""紹介動画を作る。  使い方: python3 doc/store/src/build_video.py 録画のフォルダー
録画(wt_clock, wt_slide, wt_rem, wt_sun の .mp4)は大きいので git に入れていない。
ffmpeg は flatpak の実行環境に入っているものを使う。"""
import pathlib, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
from build import SRC, OUT, BASE, feature
CLIPS = pathlib.Path(sys.argv[1]).resolve()
TMP = pathlib.Path(tempfile.mkdtemp(dir=CLIPS))
W, H = 1920, 1080

def png(html, name):
    f = SRC / f'_{name}.html'; f.write_text(html, encoding='utf-8'); o = TMP / f'{name}.png'
    with tempfile.TemporaryDirectory() as prof:
        subprocess.run(['google-chrome', '--headless=new', '--disable-gpu', '--hide-scrollbars', '--force-device-scale-factor=1',
                        '--default-background-color=00000000', f'--user-data-dir={prof}', f'--window-size={W},{H}',
                        f'--screenshot={o}', f.as_uri()], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=60)
    f.unlink(); return o

def ff(*a):
    subprocess.run(['flatpak', 'run', f'--filesystem={CLIPS}', f'--filesystem={OUT}', '--command=ffmpeg',
                    'org.freedesktop.Platform//25.08', '-hide_banner', '-loglevel', 'error', '-y', *map(str, a)], check=True)

CSS = BASE.replace('</style>', 'h1{top:350px;left:130px;font-size:92px;right:auto}p{top:610px;left:134px;font-size:42px}svg{position:absolute}</style>')
def frame(t, d, a, b, hole=True, extra=''):
    m = '<rect x=1120 y=80 width=640 height=1400 rx=36 fill=black />' if hole else ''
    return (f'{CSS}<div style="position:relative;width:{W}px;height:{H}px;color:#fff"><svg width={W} height={H}><defs>'
            f'<linearGradient id=g x2=0 y2=1><stop stop-color="{a}"/><stop offset=1 stop-color="{b}"/></linearGradient>'
            f'<filter id=f x=-20% y=-20% width=140% height=140%><feGaussianBlur stdDeviation=26 /></filter>'
            f'<mask id=m><rect width={W} height={H} fill=white />{m}</mask></defs><g mask="url(#m)"><rect width={W} height={H} fill="url(#g)"/>'
            + ('<rect x=1120 y=100 width=640 height=1400 rx=36 fill="#0a1432" opacity=.45 filter="url(#f)"/>' if hole else '')
            + f'</g></svg><h1>{t}</h1><p>{d}</p>{extra}</div>')
def widgets(n):
    s = 'width:590px;height:400px;border-radius:121px'
    return (f'<div class=w style="left:1010px;top:110px;{s}"><img src="shots/w_ny{n}.png"></div>'
            f'<div class=w style="left:1190px;top:570px;{s}"><img src="shots/w_la{n}.png"></div>')
END = (f'{CSS}<div style="width:{W}px;height:{H}px;background:linear-gradient(#1976c9,#2196f3);display:flex;flex-direction:column;'
       'align-items:center;justify-content:center;color:#fff"><img src="shots/icon.png" style="width:300px;border-radius:64px;box-shadow:0 24px 70px rgba(5,40,90,.4)">'
       '<div style="font-size:120px;font-weight:700;margin-top:44px;line-height:1.2">世界時計</div><div style="font-size:44px;margin-top:10px">世界の時刻を、手のひらに</div></div>')
WT = ('ホーム画面に、<br>あの街の時刻', '都市ごとに置けるウィジェット', '#1e88d8', '#a9dcf7')
P = {  # 名前: HTML
    'open': feature(W, H),
    'clock': frame('世界の時刻を、<br>ひと目で', 'お気に入りの都市を並べて表示', '#2b4c8c', '#f2a07b'),
    'slide': frame('スライドするだけで<br>時差計算', '5つの都市の時刻が、いっしょに動く', '#2f7fc4', '#9fcfe8'),
    'w1': frame(*WT, False, widgets('')), 'w2': frame(*WT, False, widgets('2')),
    'rem': frame('約束の時刻を、<br>相手の街の時刻でも', 'リマインダーで通知', '#3a6fb0', '#f6cf9a'),
    'sun': frame('日の出と月の形も、<br>街ごとに', '日の出・日の入り、月齢、今後の月相', '#272f66', '#8a6aa8'),
    'end': END,
}
# 場面: (画像, 録画, 録画の開始, 秒)
SCENES = [('open', None, 0, 3.2), ('clock', 'wt_clock', 1.0, 7.1), ('slide', 'wt_slide', .5, 6.4), ('w1', None, 0, 2.3),
          ('w2', None, 0, 2.2), ('rem', 'wt_rem', .5, 4.6), ('sun', 'wt_sun', .5, 5.0), ('end', None, 0, 2.6)]
X = .5  # 場面の重なり(秒)

def scene(i):
    n, clip, ss, d = SCENES[i]; o = TMP / f's{i}.mp4'; img = ['-loop', 1, '-framerate', 30, '-t', d, '-i', TMP / f'{n}.png']
    enc = ['-t', d, '-r', 30, '-c:v', 'libx264', '-crf', 12, '-preset', 'veryfast', '-pix_fmt', 'yuv420p', o]
    if clip:
        ff(*img, '-i', CLIPS / f'{clip}.mp4', '-filter_complex',
           f'[1]fps=30,trim=start={ss},setpts=PTS-STARTPTS,tpad=stop_mode=clone:stop_duration=9,crop=1080:2210:0:121,scale=640:1310:flags=lanczos,'
           f'pad={W}:1400:1120:80,crop={W}:{H}:0:0[c];[c][0]overlay=shortest=1,format=yuv420p', *enc)
    else:
        ff(*img, '-vf', 'format=yuv420p', *enc)
    return o

if __name__ == '__main__':
    with ThreadPoolExecutor(3) as ex:
        list(ex.map(lambda kv: png(kv[1], kv[0]), P.items()))
        S = list(ex.map(scene, range(len(SCENES))))
    f, last, t = [], '[0]', 0
    for i in range(1, len(S)):
        t += SCENES[i-1][3] - X
        f.append(f'{last}[{i}]xfade=transition=fade:duration={X}:offset={t:.2f}[x{i}]'); last = f'[x{i}]'
    ff(*[a for s in S for a in ('-i', s)], '-filter_complex', ';'.join(f), '-map', last, '-c:v', 'libx264', '-crf', 18,
       '-preset', 'medium', '-pix_fmt', 'yuv420p', '-movflags', '+faststart', OUT / 'promo_1080p.mp4')
    subprocess.run(['rm', '-r', str(TMP)])
