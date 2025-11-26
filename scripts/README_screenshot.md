# スクリーンショット加工スクリプト

Google PlayやApp Storeなどのストア用にスクリーンショットに外枠、背景、タイトル、説明文を追加するPythonスクリプトです。

## 特徴

✨ **主な機能**
- 📱 スクリーンショットのサイズを自動認識
- 🎨 カスタマイズ可能な背景色・グラデーション
- 🖼️ デバイスフレーム（角丸の外枠）
- 💫 ドロップシャドウ効果
- 📝 タイトルと説明文の追加
- 🎯 プリセット設定（Google Play、App Store、Minimal）
- 📦 バッチ処理（複数画像の一括処理）

## 必要なパッケージ

```bash
pip install Pillow
```

## 基本的な使い方

### シンプルな使い方

```bash
# 基本
python scripts/add_screenshot_frame.py screenshot.png output.png

# グラデーション背景
python scripts/add_screenshot_frame.py screenshot.png output.png --gradient

# 背景色を指定
python scripts/add_screenshot_frame.py screenshot.png output.png --background-color "#1a1a2e"
```

### タイトルと説明文を追加

```bash
# タイトルのみ
python scripts/add_screenshot_frame.py screenshot.png output.png \
  --title "世界時計"

# タイトルと説明文
python scripts/add_screenshot_frame.py screenshot.png output.png \
  --title "世界時計" \
  --description "タイムゾーン検索"

# タイトルを下部に配置
python scripts/add_screenshot_frame.py screenshot.png output.png \
  --title "世界時計" \
  --title-position bottom
```

### プリセットを使用

```bash
# Google Play用
python scripts/add_screenshot_frame.py screenshot.png output.png --preset google-play

# App Store用
python scripts/add_screenshot_frame.py screenshot.png output.png --preset app-store

# ミニマル
python scripts/add_screenshot_frame.py screenshot.png output.png --preset minimal
```

### バッチ処理

```bash
# ディレクトリ内の全画像を一括処理
python scripts/add_screenshot_frame.py --batch screenshots/ output/

# プリセットとタイトルを使用
python scripts/add_screenshot_frame.py --batch screenshots/ output/ \
  --preset google-play \
  --title "世界時計"
```

## オプション一覧

### 基本オプション

- `--preset`, `-ps`: プリセット設定を使用 (`google-play`, `app-store`, `minimal`)
- `--batch`, `-b`: バッチ処理モード

### 背景設定

- `--background-color`, `-bg`: 背景色 (例: `"#1a1a2e"` or `"26,26,46"`)
- `--gradient`, `-g`: グラデーション背景を使用

### フレーム設定

- `--frame-color`, `-fc`: フレームの色 (デフォルト: `"50,50,50"`)
- `--frame-width`, `-fw`: フレームの幅 (px) (デフォルト: `20`)
- `--corner-radius`, `-cr`: 角の丸み (px) (デフォルト: `40`)
- `--no-shadow`: 影を追加しない
- `--padding`, `-p`: 背景の余白 (px) (デフォルト: `100`)

### テキスト設定

- `--title`, `-t`: タイトルテキスト
- `--description`, `-d`: 説明文テキスト
- `--title-size`, `-ts`: タイトルのフォントサイズ (px) (デフォルト: `72`)
- `--description-size`, `-ds`: 説明文のフォントサイズ (px) (デフォルト: `48`)
- `--text-color`, `-tc`: テキストの色 (デフォルト: `"255,255,255"` 白)
- `--title-position`, `-tp`: タイトルの位置 (`top` or `bottom`) (デフォルト: `top`)

## プリセット詳細

### Google Play (`google-play`)
- ダークブルーのグラデーション背景
- 影あり、角丸40px
- タイトル: 72px、説明文: 48px

### App Store (`app-store`)
- ライトグレーの背景
- 影あり、角丸35px
- タイトル: 64px、説明文: 42px

### Minimal (`minimal`)
- 白背景
- 影なし、角丸20px
- タイトル: 56px、説明文: 36px

## 実用例

### Google Play用スクリーンショット作成

```bash
# 1枚の画像
python scripts/add_screenshot_frame.py screenshot1.png output1.png \
  --preset google-play \
  --title "世界時計" \
  --description "タイムゾーン検索"

# 複数の画像を一括処理
python scripts/add_screenshot_frame.py --batch screenshots/ output/ \
  --preset google-play \
  --title "世界時計"
```

### カスタムデザイン

```bash
python scripts/add_screenshot_frame.py screenshot.png output.png \
  --background-color "#2c3e50" \
  --frame-width 30 \
  --corner-radius 50 \
  --padding 120 \
  --title "My App" \
  --description "Awesome Features" \
  --title-size 80 \
  --text-color "255,200,100"
```

### バッチ処理スクリプト例

```bash
#!/bin/bash
# screenshots_batch.sh

# 入力ディレクトリと出力ディレクトリ
INPUT_DIR="screenshots"
OUTPUT_DIR="screenshots_framed"

# Google Play用に一括処理
python scripts/add_screenshot_frame.py --batch "$INPUT_DIR" "$OUTPUT_DIR" \
  --preset google-play \
  --title "世界時計" \
  --description "世界中のタイムゾーンを検索"

echo "完了! 出力先: $OUTPUT_DIR"
```

## Tips

### 日本語フォントについて

スクリプトは以下のフォントを自動的に検索します:
- Linux: Noto Sans CJK
- macOS: ヒラギノ角ゴシック
- Windows: MS Gothic

フォントが見つからない場合はデフォルトフォントが使用されます。

### 推奨画像サイズ

- **Google Play**: 1080x1920 (縦長) または 1920x1080 (横長)
- **App Store**: 1242x2688 (iPhone) または 2048x2732 (iPad)

### パフォーマンス

大量の画像を処理する場合、バッチ処理モード (`--batch`) を使用すると効率的です。

## トラブルシューティング

### フォントが表示されない

システムに日本語フォントがインストールされているか確認してください:

```bash
# Ubuntu/Debian
sudo apt-get install fonts-noto-cjk

# macOS (Homebrew)
brew install font-noto-sans-cjk
```

### 画像が大きすぎる

`--padding` オプションで余白を調整できます:

```bash
python scripts/add_screenshot_frame.py screenshot.png output.png --padding 50
```
