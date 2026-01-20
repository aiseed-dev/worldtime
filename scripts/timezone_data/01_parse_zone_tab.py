#!/usr/bin/env python3
"""
01_parse_zone_tab.py
zone.tabをパースして基本情報を抽出
"""
import json
import re
from pathlib import Path

# パス設定
SCRIPT_DIR = Path(__file__).parent
INPUT_FILE = SCRIPT_DIR / "data" / "input" / "zone.tab"
OUTPUT_FILE = SCRIPT_DIR / "data" / "intermediate" / "parsed.json"


def parse_zone_tab(file_path: Path) -> dict:
    """zone.tabをパースしてタイムゾーン情報を抽出"""
    timezones = {}
    
    with open(file_path, 'r', encoding='utf-8') as f:
        for line in f:
            # コメント行や空行をスキップ
            line = line.strip()
            if not line or line.startswith('#'):
                continue
            
            # タブ区切りでパース
            # 形式: country_code\tcoordinates\ttimezone_name\tcomment(optional)
            parts = line.split('\t')
            if len(parts) < 3:
                continue
            
            country_code = parts[0]
            coordinates = parts[1]
            tz_name = parts[2]
            region_en = parts[3] if len(parts) > 3 else None
            
            timezones[tz_name] = {
                "country_code": country_code,
                "coordinates": coordinates,
                "region_en": region_en,
            }
    
    return timezones


def main():
    print(f"Parsing: {INPUT_FILE}")
    
    if not INPUT_FILE.exists():
        print(f"Error: {INPUT_FILE} not found")
        return
    
    timezones = parse_zone_tab(INPUT_FILE)
    
    # 出力ディレクトリ作成
    OUTPUT_FILE.parent.mkdir(parents=True, exist_ok=True)
    
    # JSON出力
    with open(OUTPUT_FILE, 'w', encoding='utf-8') as f:
        json.dump(timezones, f, ensure_ascii=False, indent=2)
    
    print(f"Parsed {len(timezones)} timezones")
    print(f"Output: {OUTPUT_FILE}")


if __name__ == "__main__":
    main()
