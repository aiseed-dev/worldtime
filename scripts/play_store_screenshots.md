# Play Store スクリーンショット計画

Google Play Storeに掲載する8枚のスクリーンショットの構成案です。

## スクリーンショット構成（8枚）

### 1. メイン画面 - 世界時計一覧
**タイトル**: 世界時計
**説明文**: お気に入りの都市の時刻を一目で確認

**撮影内容**:
- お気に入り登録された複数の都市（東京、ニューヨーク、ロンドン、パリなど）
- 各都市の現在時刻とタイムゾーン
- アナログ時計表示
- サマータイム表示

**アピールポイント**: アプリの中核機能を示す最重要画面

---

### 2. 地点検索画面
**タイトル**: 都市を検索
**説明文**: 世界中の都市を日本語・英語で検索

**撮影内容**:
- 検索バーに「ニューヨーク」などを入力
- 検索結果リスト（国旗付き）
- 日本語/英語切り替えボタン
- セクションインデックス（50音/ABC）

**アピールポイント**: 使いやすい検索機能と多言語対応

---

### 3. 地点詳細画面 - タイムゾーン情報
**タイトル**: 詳細なタイムゾーン情報
**説明文**: 現在時刻、UTC差、サマータイム情報を表示

**撮影内容**:
- 選択した都市の詳細情報
- 現在時刻（大きく表示）
- UTCオフセット
- サマータイムスケジュール
- 地理情報（緯度・経度）

**アピールポイント**: 充実した情報量

---

### 4. 地点詳細画面 - サマータイムスケジュール
**タイトル**: サマータイム対応
**説明文**: 次回のサマータイム切り替え日時を確認

**撮影内容**:
- サマータイムスケジュールカード
- 開始日時と終了日時
- カウントダウン表示
- 視覚的なインジケーター

**アピールポイント**: サマータイムの詳細管理

---

### 5. 国別タイムゾーン - アメリカ
**タイトル**: 国別タイムゾーン
**説明文**: 複数のタイムゾーンを持つ国も一覧表示

**撮影内容**:
- アメリカの複数タイムゾーン（東部、中部、山岳部、太平洋）
- 各タイムゾーンの現在時刻
- タイムゾーンごとのコメント
- 時計ウィジェット

**アピールポイント**: 複雑なタイムゾーンも分かりやすく

---

### 6. 国別詳細画面 - タイムゾーン情報
**タイトル**: 国の詳細情報
**説明文**: 各国のタイムゾーン制度を詳しく解説

**撮影内容**:
- 国全体のタイムゾーン説明
- 歴史的タイムゾーン情報
- 各タイムゾーンの詳細リスト
- タップして地点詳細へ遷移

**アピールポイント**: 教育的な価値のある情報

---

### 7. リマインダー設定画面
**タイトル**: リマインダー機能
**説明文**: 指定した都市の時刻で通知を受け取る

**撮影内容**:
- リマインダー一覧
- 各リマインダーの設定（都市、時刻、繰り返し）
- ON/OFF切り替え
- 追加ボタン

**アピールポイント**: 実用的なリマインダー機能

---

### 8. ダークモード
**タイトル**: ダークモード対応
**説明文**: 目に優しいダークテーマ

**撮影内容**:
- ダークモードでのメイン画面
- 美しいダークUIデザイン
- 視認性の高い配色
- 夜間でも見やすい

**アピールポイント**: モダンなUI/UX

---

## スクリーンショット作成コマンド

```bash
# 1. メイン画面
python scripts/add_screenshot_frame.py screenshots/01_main.png output/01_main_framed.png \
  --preset google-play \
  --title "世界時計" \
  --description "お気に入りの都市の時刻を一目で確認"

# 2. 地点検索画面
python scripts/add_screenshot_frame.py screenshots/02_search.png output/02_search_framed.png \
  --preset google-play \
  --title "都市を検索" \
  --description "世界中の都市を日本語・英語で検索"

# 3. 地点詳細画面 - タイムゾーン情報
python scripts/add_screenshot_frame.py screenshots/03_location_detail.png output/03_location_detail_framed.png \
  --preset google-play \
  --title "詳細なタイムゾーン情報" \
  --description "現在時刻、UTC差、サマータイム情報を表示"

# 4. 地点詳細画面 - サマータイムスケジュール
python scripts/add_screenshot_frame.py screenshots/04_dst_schedule.png output/04_dst_schedule_framed.png \
  --preset google-play \
  --title "サマータイム対応" \
  --description "次回のサマータイム切り替え日時を確認"

# 5. 国別タイムゾーン - アメリカ
python scripts/add_screenshot_frame.py screenshots/05_country_timezones.png output/05_country_timezones_framed.png \
  --preset google-play \
  --title "国別タイムゾーン" \
  --description "複数のタイムゾーンを持つ国も一覧表示"

# 6. 国別詳細画面 - アメリカ
python scripts/add_screenshot_frame.py screenshots/06_country_detail.png output/06_country_detail_framed.png \
  --preset google-play \
  --title "国の詳細情報" \
  --description "各国のタイムゾーン制度を詳しく解説"

# 7. リマインダー設定画面
python scripts/add_screenshot_frame.py screenshots/07_reminder.png output/07_reminder_framed.png \
  --preset google-play \
  --title "リマインダー機能" \
  --description "指定した都市の時刻で通知を受け取る"

# 8. ダークモード
python scripts/add_screenshot_frame.py screenshots/08_dark_mode.png output/08_dark_mode_framed.png \
  --preset google-play \
  --title "ダークモード対応" \
  --description "目に優しいダークテーマ"
```

## バッチ処理版

```bash
#!/bin/bash
# play_store_screenshots.sh

# スクリーンショット情報の配列
declare -a TITLES=(
  "世界時計"
  "都市を検索"
  "詳細なタイムゾーン情報"
  "サマータイム対応"
  "国別タイムゾーン"
  "国の詳細情報"
  "リマインダー機能"
  "ダークモード対応"
)

declare -a DESCRIPTIONS=(
  "お気に入りの都市の時刻を一目で確認"
  "世界中の都市を日本語・英語で検索"
  "現在時刻、UTC差、サマータイム情報を表示"
  "次回のサマータイム切り替え日時を確認"
  "複数のタイムゾーンを持つ国も一覧表示"
  "各国のタイムゾーン制度を詳しく解説"
  "指定した都市の時刻で通知を受け取る"
  "目に優しいダークテーマ"
)

# 入力・出力ディレクトリ
INPUT_DIR="screenshots"
OUTPUT_DIR="output"

# 出力ディレクトリを作成
mkdir -p "$OUTPUT_DIR"

# 各スクリーンショットを処理
for i in {0..7}; do
  num=$(printf "%02d" $((i + 1)))
  input_file="$INPUT_DIR/${num}_*.png"
  output_file="$OUTPUT_DIR/${num}_framed.png"
  
  # ファイルが存在する場合のみ処理
  if ls $input_file 1> /dev/null 2>&1; then
    actual_input=$(ls $input_file | head -1)
    echo "Processing: $actual_input"
    
    python scripts/add_screenshot_frame.py "$actual_input" "$output_file" \
      --preset google-play \
      --title "${TITLES[$i]}" \
      --description "${DESCRIPTIONS[$i]}"
  else
    echo "Warning: $input_file not found, skipping..."
  fi
done

echo "✓ Complete! Output directory: $OUTPUT_DIR"
```

## 撮影のポイント

1. **統一感**: 全てのスクリーンショットで同じデバイス、同じ時刻帯を使用
2. **データの充実**: ダミーデータではなく、実際に使用する想定のデータを表示
3. **視認性**: 文字が読みやすいサイズで撮影
4. **ストーリー**: 1→8の順で見たときに、アプリの全体像が分かるように構成
5. **ダークモード**: 最後にダークモードを配置して、デザインの幅を示す

## 推奨サイズ

- **縦長**: 1080 x 1920 (9:16)
- **横長**: 1920 x 1080 (16:9)

Google Playは縦長を推奨していますが、タブレット用に横長も用意すると良いでしょう。
