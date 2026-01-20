# タイムゾーンデータ生成システム設計書

## 概要

IANA Time Zone Database (zone.tab) をベースに、Flutterアプリ（Dartコード）とウェブサイト（JSON）用のタイムゾーンデータを生成。

---

## 出力

### 1. Flutter用: `lib/data/timezone_data.dart`

```dart
/// タイムゾーンデータ（自動生成）
const Map<String, TimezoneInfo> timezoneData = {
  'Asia/Tokyo': TimezoneInfo(
    regionEn: null,
    regionJa: null,
    abbr: TimezoneAbbr(
      standard: 'JST',
      standardEn: 'Japan Standard Time',
      standardJa: '日本標準時',
    ),
    dstPeriod: null,
    notes: null,
  ),
  'America/New_York': TimezoneInfo(
    regionEn: 'Eastern (most areas)',
    regionJa: '東部（大部分の地域）',
    abbr: TimezoneAbbr(
      standard: 'EST',
      standardEn: 'Eastern Standard Time',
      standardJa: '東部標準時',
      daylight: 'EDT',
      daylightEn: 'Eastern Daylight Time',
      daylightJa: '東部夏時間',
    ),
    dstPeriod: DstPeriod(
      en: 'Second Sunday of March to First Sunday of November',
      ja: '3月の第2日曜日から11月の第1日曜日まで',
    ),
    notes: null,
  ),
};
```

### 2. Website用: `website/static/data/timezones.json`

同じ構造のJSONファイル。

---

## ディレクトリ構成

```
scripts/timezone_data/
├── README.md
├── requirements.txt
├── generate_all.py              # 全ステップを実行
│
├── 01_parse_zone_tab.py
├── 02_enrich_with_pytz.py
├── 03_translate_with_claude.py
├── 04_generate_output.py
│
├── data/
│   ├── input/
│   │   └── zone.tab
│   ├── intermediate/
│   │   ├── parsed.json
│   │   ├── enriched.json
│   │   └── translated.json
│   └── output/
│       ├── timezone_data.dart
│       └── timezones.json
│
└── utils/
    └── claude_translator.py
```

---

## 処理フロー

```
zone.tab
    ↓ 01_parse_zone_tab.py
parsed.json (基本情報)
    ↓ 02_enrich_with_pytz.py (pytzでDST遷移を取得)
enriched.json (DST情報追加)
    ↓ 03_translate_with_claude.py (Claude SDKで翻訳)
translated.json (日本語追加)
    ↓ 04_generate_output.py
timezone_data.dart + timezones.json
```

---

## pytzでのDST遷移取得

```python
import pytz
from datetime import datetime, timedelta

def get_dst_info(tz_name: str) -> dict:
    tz = pytz.timezone(tz_name)
    
    # DST遷移時刻リスト
    transitions = getattr(tz, '_utc_transition_times', [])
    
    if not transitions:
        return {'has_dst': False, 'transitions': []}
    
    # 最新の遷移情報を取得
    now = datetime.utcnow()
    future_transitions = [t for t in transitions if t > now][:4]
    
    return {
        'has_dst': True,
        'transitions': [t.isoformat() for t in future_transitions]
    }
```

---

## 略称フルネーム初期データ

よく使われる略称は事前に定義、不明なものはClaudeで生成。

```python
KNOWN_ABBR = {
    'JST': ('Japan Standard Time', '日本標準時'),
    'EST': ('Eastern Standard Time', '東部標準時'),
    'EDT': ('Eastern Daylight Time', '東部夏時間'),
    'PST': ('Pacific Standard Time', '太平洋標準時'),
    'PDT': ('Pacific Daylight Time', '太平洋夏時間'),
    'UTC': ('Coordinated Universal Time', '協定世界時'),
    'GMT': ('Greenwich Mean Time', 'グリニッジ標準時'),
    'CET': ('Central European Time', '中央ヨーロッパ時間'),
    'CEST': ('Central European Summer Time', '中央ヨーロッパ夏時間'),
    # ... 他の略称
}
```

---

## requirements.txt

```
pytz>=2024.1
claude-agent-sdk>=0.1.0
```

---

## 実行

```bash
cd scripts/timezone_data
pip install -r requirements.txt
python generate_all.py
```
