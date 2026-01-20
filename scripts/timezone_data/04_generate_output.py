#!/usr/bin/env python3
"""
04_generate_output.py
Flutter用Dartコードとウェブサイト用JSONを生成
"""
import json
from pathlib import Path
from datetime import datetime

# パス設定
SCRIPT_DIR = Path(__file__).parent
INPUT_FILE = SCRIPT_DIR / "data" / "intermediate" / "translated.json"
OUTPUT_JSON = SCRIPT_DIR / "data" / "output" / "timezones.json"
OUTPUT_DART = SCRIPT_DIR / "data" / "output" / "timezone_data.dart"

# Flutter プロジェクトへのコピー先
FLUTTER_OUTPUT = SCRIPT_DIR.parent.parent / "lib" / "data" / "timezone_data.dart"
WEBSITE_OUTPUT = SCRIPT_DIR.parent.parent / "website" / "static" / "data" / "timezones_enriched.json"


def generate_dart_code(timezones: dict) -> str:
    """Flutter用Dartコードを生成"""
    lines = [
        "// タイムゾーンデータ（自動生成）",
        f"// Generated: {datetime.now().isoformat()}",
        "// Do not edit manually. Run scripts/timezone_data/generate_all.py to regenerate.",
        "",
        "/// タイムゾーン略称情報",
        "class TimezoneAbbr {",
        "  final String? standard;",
        "  final String? standardEn;",
        "  final String? standardJa;",
        "  final String? daylight;",
        "  final String? daylightEn;",
        "  final String? daylightJa;",
        "",
        "  const TimezoneAbbr({",
        "    this.standard,",
        "    this.standardEn,",
        "    this.standardJa,",
        "    this.daylight,",
        "    this.daylightEn,",
        "    this.daylightJa,",
        "  });",
        "}",
        "",
        "/// タイムゾーン情報",
        "class TimezoneInfo {",
        "  final String? regionEn;",
        "  final String? regionJa;",
        "  final TimezoneAbbr abbr;",
        "  final bool hasDst;",
        "  final String? notes;",
        "",
        "  const TimezoneInfo({",
        "    this.regionEn,",
        "    this.regionJa,",
        "    required this.abbr,",
        "    this.hasDst = false,",
        "    this.notes,",
        "  });",
        "}",
        "",
        "/// タイムゾーンデータマップ",
        "const Map<String, TimezoneInfo> timezoneData = {",
    ]
    
    for tz_name, data in timezones.items():
        abbr_data = data.get('abbr', {})
        has_dst = data.get('has_dst', False)
        notes = data.get('notes')  # 文字列
        
        # 略称を分類（standard: dst=false, daylight: dst=true）
        standard_abbr = None
        standard_en = None
        standard_ja = None
        daylight_abbr = None
        daylight_en = None
        daylight_ja = None
        
        for abbr, info in abbr_data.items():
            if info.get('dst') == True:
                daylight_abbr = abbr
                daylight_en = info.get('en')
                daylight_ja = info.get('ja')
            elif info.get('dst') == False:
                standard_abbr = abbr
                standard_en = info.get('en')
                standard_ja = info.get('ja')
            else:
                # dst=None (DST廃止等) は標準時として扱う
                if standard_abbr is None:
                    standard_abbr = abbr
                    standard_en = info.get('en')
                    standard_ja = info.get('ja')
        
        lines.append(f"  '{tz_name}': TimezoneInfo(")
        
        region_en = data.get('region_en')
        region_ja = data.get('region_ja')
        if region_en:
            lines.append(f"    regionEn: '{_escape_dart_string(region_en)}',")
        if region_ja:
            lines.append(f"    regionJa: '{_escape_dart_string(region_ja)}',")
        
        lines.append("    abbr: TimezoneAbbr(")
        if standard_abbr:
            lines.append(f"      standard: '{standard_abbr}',")
        if standard_en:
            lines.append(f"      standardEn: '{_escape_dart_string(standard_en)}',")
        if standard_ja:
            lines.append(f"      standardJa: '{_escape_dart_string(standard_ja)}',")
        if daylight_abbr:
            lines.append(f"      daylight: '{daylight_abbr}',")
        if daylight_en:
            lines.append(f"      daylightEn: '{_escape_dart_string(daylight_en)}',")
        if daylight_ja:
            lines.append(f"      daylightJa: '{_escape_dart_string(daylight_ja)}',")
        lines.append("    ),")
        
        lines.append(f"    hasDst: {str(has_dst).lower()},")
        
        if notes:
            lines.append(f"    notes: '{_escape_dart_string(notes)}',")
        
        lines.append("  ),")
    
    lines.append("};")
    lines.append("")
    
    return "\n".join(lines)


def _escape_dart_string(s: str) -> str:
    """Dart文字列用にエスケープ"""
    return s.replace("\\", "\\\\").replace("'", "\\'").replace("\n", "\\n")


def generate_json(timezones: dict) -> dict:
    """ウェブサイト用JSONを生成（不要なフィールドを除去）"""
    output = {}
    for tz_name, data in timezones.items():
        output[tz_name] = {
            'region_en': data.get('region_en'),
            'region_ja': data.get('region_ja'),
            'abbr': data.get('abbr'),
            'dst_period': data.get('dst_period'),
            'notes': data.get('notes'),
        }
    return output


def main():
    print(f"Reading: {INPUT_FILE}")
    
    if not INPUT_FILE.exists():
        print(f"Error: {INPUT_FILE} not found. Run 03_translate_with_claude.py first.")
        return
    
    with open(INPUT_FILE, 'r', encoding='utf-8') as f:
        timezones = json.load(f)
    
    # Dartコード生成
    dart_code = generate_dart_code(timezones)
    OUTPUT_DART.parent.mkdir(parents=True, exist_ok=True)
    with open(OUTPUT_DART, 'w', encoding='utf-8') as f:
        f.write(dart_code)
    print(f"Generated: {OUTPUT_DART}")
    
    # JSON生成
    json_data = generate_json(timezones)
    OUTPUT_JSON.parent.mkdir(parents=True, exist_ok=True)
    with open(OUTPUT_JSON, 'w', encoding='utf-8') as f:
        json.dump(json_data, f, ensure_ascii=False, indent=2)
    print(f"Generated: {OUTPUT_JSON}")
    
    # Flutterプロジェクトにコピー
    FLUTTER_OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    with open(FLUTTER_OUTPUT, 'w', encoding='utf-8') as f:
        f.write(dart_code)
    print(f"Copied to: {FLUTTER_OUTPUT}")
    
    # Websiteにコピー
    WEBSITE_OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    with open(WEBSITE_OUTPUT, 'w', encoding='utf-8') as f:
        json.dump(json_data, f, ensure_ascii=False, indent=2)
    print(f"Copied to: {WEBSITE_OUTPUT}")
    
    print(f"\nTotal: {len(timezones)} timezones")


if __name__ == "__main__":
    main()
