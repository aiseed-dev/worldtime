# Google Play 用の画像と動画（1.2.0）

| ファイル | 使う場所 | 大きさ |
|---|---|---|
| `feature_graphic.png` | フィーチャー グラフィック | 1024×500 |
| `phone_01`〜`phone_08` | スマートフォンのスクリーンショット（この順） | 1080×1920 |
| `promo_1080p.mp4` | YouTube に上げ、その URL をプレビュー動画に登録 | 1920×1080、約 30 秒、音なし |

画面は Pixel 8a で撮った Google Play 版 1.2.0 (18) のもの。個人の通知が写らないよう、ステータスバーは切り取っている。

作り直すとき: `python3 doc/store/src/build.py`（画像）、`python3 doc/store/src/build_video.py 録画のフォルダー`（動画）。
動画と元の録画は大きいので git に入れていない。
