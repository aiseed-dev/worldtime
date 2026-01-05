#!/usr/bin/env python3
"""
zone.tab から地点ごとの個別タイムゾーンファイルを生成
出力: static/data/tz/{timezone}.json （例: Asia_Tokyo.json）

各ファイルは遷移リスト形式:
[{"start":..., "end":..., "offset":..., "abbr":..., "dst":...}, ...]
"""

import json
import os
from datetime import datetime, timedelta
import pytz


def parse_zone_tab(path: str) -> list[str]:
    """zone.tabからタイムゾーン名を取得"""
    timezones = []
    with open(path, 'r', encoding='utf-8') as f:
        for line in f:
            line = line.strip()
            # コメント行とヘッダーをスキップ
            if not line or line.startswith('#'):
                continue
            # フォーマット: country-code  coordinates  timezone  [comments]
            parts = line.split('\t')
            if len(parts) >= 3:
                tz_name = parts[2]
                timezones.append(tz_name)
    return sorted(set(timezones))


def get_timezone_transitions(timezone_name: str) -> list[dict]:
    """タイムゾーンの遷移データを取得（1年前〜3年後）"""
    try:
        tz = pytz.timezone(timezone_name)
    except Exception as e:
        print(f"  警告: {timezone_name} の読み込みに失敗: {e}")
        return []
    
    now = datetime.now()
    start_date = now - timedelta(days=365)
    end_date = now + timedelta(days=3 * 365)
    
    transitions = []
    check_date = start_date
    
    # 初期値
    dt = tz.localize(datetime(check_date.year, check_date.month, check_date.day, 12, 0))
    prev_offset = int(dt.utcoffset().total_seconds())
    prev_abbr = dt.tzname()
    prev_dst = bool(dt.dst() and dt.dst().total_seconds() > 0)
    transition_start = int(dt.timestamp() * 1000)
    
    while check_date < end_date:
        dt = tz.localize(datetime(check_date.year, check_date.month, check_date.day, 12, 0))
        offset = int(dt.utcoffset().total_seconds())
        abbr = dt.tzname()
        dst = bool(dt.dst() and dt.dst().total_seconds() > 0)
        
        if offset != prev_offset or abbr != prev_abbr:
            transitions.append({
                "start": transition_start,
                "end": int(dt.timestamp() * 1000),
                "offset": prev_offset,
                "abbr": prev_abbr,
                "dst": prev_dst
            })
            transition_start = int(dt.timestamp() * 1000)
            prev_offset = offset
            prev_abbr = abbr
            prev_dst = dst
        
        check_date += timedelta(days=1)
    
    # 最後の期間
    transitions.append({
        "start": transition_start,
        "end": int(end_date.timestamp() * 1000),
        "offset": prev_offset,
        "abbr": prev_abbr,
        "dst": prev_dst
    })
    
    return transitions


def main():
    script_dir = os.path.dirname(os.path.abspath(__file__))
    zone_tab_path = os.path.join(script_dir, 'static', 'data', 'zone.tab')
    output_dir = os.path.join(script_dir, 'static', 'data', 'tz')
    
    # 出力ディレクトリを作成
    os.makedirs(output_dir, exist_ok=True)
    
    # zone.tabからタイムゾーン一覧を取得
    print(f"zone.tabを読み込み中: {zone_tab_path}")
    timezones = parse_zone_tab(zone_tab_path)
    print(f"タイムゾーン数: {len(timezones)}")
    
    total_size = 0
    success_count = 0
    for i, tz_name in enumerate(timezones):
        transitions = get_timezone_transitions(tz_name)
        if not transitions:
            continue
        
        # ファイル名: Asia/Tokyo -> Asia_Tokyo.json
        safe_name = tz_name.replace('/', '_')
        output_path = os.path.join(output_dir, f"{safe_name}.json")
        
        with open(output_path, 'w', encoding='utf-8') as f:
            json.dump(transitions, f, ensure_ascii=False, separators=(',', ':'))
        
        file_size = os.path.getsize(output_path)
        total_size += file_size
        success_count += 1
        
        if (i + 1) % 50 == 0:
            print(f"[{i+1}/{len(timezones)}] 処理中...")
    
    print(f"\n完了: {success_count} ファイル, 合計 {total_size / 1024:.1f} KB")
    print(f"出力先: {output_dir}")


if __name__ == "__main__":
    main()
