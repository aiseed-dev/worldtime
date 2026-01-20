# Timezone Data Generation

zone.tab をベースに、Flutter用Dartコードとウェブサイト用JSONを生成するツール。

## 前提条件

```bash
pip install pytz
# 翻訳機能を使う場合
pip install claude-agent-sdk
```

## TZDBダウンロード（別コマンド）

```bash
# 最新版をダウンロード
python download_tzdb.py

# 特定バージョンをダウンロード
python download_tzdb.py 2024a
```

ダウンロードされるファイル:
- `zone.tab` - タイムゾーン一覧
- `zone1970.tab` - 1970年以降のタイムゾーン
- `iso3166.tab` - 国コード
- `backward` - 後方互換エイリアス
- その他TZDB全ファイル

## データ生成

```bash
cd scripts/timezone_data
python generate_all.py
```

または個別に実行:

```bash
python 01_parse_zone_tab.py         # zone.tabをパース
python 02_enrich_with_pytz.py       # DST情報を追加
python 03_translate_with_claude.py  # 日本語翻訳
python 04_generate_output.py        # Dart/JSON出力
```

## 出力

- `lib/data/timezone_data.dart` - Flutter用
- `website/static/data/timezones_enriched.json` - ウェブサイト用
