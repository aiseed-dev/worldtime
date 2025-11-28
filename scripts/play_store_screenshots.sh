#!/bin/bash
# play_store_screenshots.sh

# スクリーンショット情報の配列
declare -a TITLES=(
  "世界時計"
  "都市を検索"
  "詳細なタイムゾーン情報"
  "サマータイム対応"
  "時差早見表"
  "国の詳細情報"
  "リマインダー機能"
  "ダークモード対応"
)

declare -a DESCRIPTIONS=(
  "お気に入りの都市の時刻を一目で確認"
  "世界中の都市を日本語・英語で検索"
  "現在時刻、UTC差、サマータイム情報を表示"
  "次のサマータイムはいつ？を解決"
  "未来の会議調整も、この一枚で"
  "複雑なタイムゾーンも完全網羅"
  "「現地時間」で通知をセット"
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

    python add_screenshot_frame.py "$actual_input" "$output_file" \
      --preset google-play \
      --title "${TITLES[$i]}" \
      --description "${DESCRIPTIONS[$i]}"
  else
    echo "Warning: $input_file not found, skipping..."
  fi
done

echo "✓ Complete! Output directory: $OUTPUT_DIR"