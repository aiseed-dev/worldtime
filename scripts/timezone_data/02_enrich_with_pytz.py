#!/usr/bin/env python3
"""
02_enrich_with_pytz.py
pytzを使ってDST情報と略称を取得
タイムゾーン遷移データ（過去1年、将来3年）を個別ファイルで生成
"""
import json
import calendar
from pathlib import Path
from datetime import datetime, timedelta
import pytz

# パス設定
SCRIPT_DIR = Path(__file__).parent
INPUT_FILE = SCRIPT_DIR / "data" / "intermediate" / "parsed.json"
OUTPUT_FILE = SCRIPT_DIR / "data" / "intermediate" / "enriched.json"
TRANSITIONS_DIR = SCRIPT_DIR / "data" / "output" / "transitions"

# 遷移データの期間設定
YEARS_PAST = 1
YEARS_FUTURE = 3

# DST判定が反転しているタイムゾーン
# アイルランドは法的にIST(UTC+1)を標準時、GMT(UTC+0)を冬時間と定義
# pytzはこれに従うが、実用的にはオフセットが大きい方がDSTとして扱う
DST_INVERTED_TIMEZONES = {
    'Europe/Dublin': {
        'standard_abbr': 'GMT',   # 実用的な標準時（冬）
        'dst_abbr': 'IST',        # 実用的なDST（夏）
        'note': 'Ireland legally defines IST as standard time, but uses same clock changes as UK'
    },
}

# ラマダン期間の時計変更（DSTではない）
# モロッコ：ラマダン期間中にUTC+0に戻す、それ以外はUTC+1
# 時計変更はあるがDSTではないため、dst=false, has_dst=falseに固定
RAMADAN_CLOCK_CHANGE_TIMEZONES = {
    'Africa/Casablanca': 'Clock changes during Ramadan period, not DST',
    'Africa/El_Aaiun': 'Western Sahara: Same as Morocco, clock changes during Ramadan',
}

# データ検証用: 期待されるDSTパターン
EXPECTED_DST_PATTERNS = {
    # タイムゾーン名: (標準時abbr, DST abbr, 標準時offset, DST offset)
    'Europe/London': ('GMT', 'BST', 0, 3600),
    'Europe/Dublin': ('GMT', 'IST', 0, 3600),
    'Europe/Paris': ('CET', 'CEST', 3600, 7200),
    'America/New_York': ('EST', 'EDT', -18000, -14400),
    'America/Los_Angeles': ('PST', 'PDT', -28800, -25200),
    'Asia/Tokyo': ('JST', None, 32400, None),  # DSTなし
}

# 既知の略称フルネーム
KNOWN_ABBR = {
    # 日本・アジア
    'JST': ('Japan Standard Time', '日本標準時'),
    'KST': ('Korea Standard Time', '韓国標準時'),
    'CST': ('China Standard Time', '中国標準時'),  # 注意: 複数の意味あり
    'HKT': ('Hong Kong Time', '香港時間'),
    'SGT': ('Singapore Time', 'シンガポール時間'),
    'IST': ('India Standard Time', 'インド標準時'),  # 注意: 複数の意味あり
    'PKT': ('Pakistan Standard Time', 'パキスタン標準時'),
    'ICT': ('Indochina Time', 'インドシナ時間'),
    'WIB': ('Western Indonesian Time', 'インドネシア西部時間'),
    'WITA': ('Central Indonesian Time', 'インドネシア中部時間'),
    'WIT': ('Eastern Indonesian Time', 'インドネシア東部時間'),
    'PHT': ('Philippine Time', 'フィリピン時間'),
    
    # 北米
    'EST': ('Eastern Standard Time', '東部標準時'),
    'EDT': ('Eastern Daylight Time', '東部夏時間'),
    'CST': ('Central Standard Time', '中部標準時'),
    'CDT': ('Central Daylight Time', '中部夏時間'),
    'MST': ('Mountain Standard Time', '山岳部標準時'),
    'MDT': ('Mountain Daylight Time', '山岳部夏時間'),
    'PST': ('Pacific Standard Time', '太平洋標準時'),
    'PDT': ('Pacific Daylight Time', '太平洋夏時間'),
    'AKST': ('Alaska Standard Time', 'アラスカ標準時'),
    'AKDT': ('Alaska Daylight Time', 'アラスカ夏時間'),
    'HST': ('Hawaii Standard Time', 'ハワイ標準時'),
    
    # ヨーロッパ
    'GMT': ('Greenwich Mean Time', 'グリニッジ標準時'),
    'UTC': ('Coordinated Universal Time', '協定世界時'),
    'WET': ('Western European Time', '西ヨーロッパ時間'),
    'WEST': ('Western European Summer Time', '西ヨーロッパ夏時間'),
    'CET': ('Central European Time', '中央ヨーロッパ時間'),
    'CEST': ('Central European Summer Time', '中央ヨーロッパ夏時間'),
    'EET': ('Eastern European Time', '東ヨーロッパ時間'),
    'EEST': ('Eastern European Summer Time', '東ヨーロッパ夏時間'),
    'BST': ('British Summer Time', '英国夏時間'),
    'IST': ('Irish Standard Time', 'アイルランド標準時'),
    'MSK': ('Moscow Standard Time', 'モスクワ標準時'),
    
    # オセアニア
    'AEST': ('Australian Eastern Standard Time', 'オーストラリア東部標準時'),
    'AEDT': ('Australian Eastern Daylight Time', 'オーストラリア東部夏時間'),
    'ACST': ('Australian Central Standard Time', 'オーストラリア中部標準時'),
    'ACDT': ('Australian Central Daylight Time', 'オーストラリア中部夏時間'),
    'AWST': ('Australian Western Standard Time', 'オーストラリア西部標準時'),
    'NZST': ('New Zealand Standard Time', 'ニュージーランド標準時'),
    'NZDT': ('New Zealand Daylight Time', 'ニュージーランド夏時間'),
    
    # 南米
    'BRT': ('Brasilia Time', 'ブラジリア時間'),
    'BRST': ('Brasilia Summer Time', 'ブラジリア夏時間'),
    'ART': ('Argentina Time', 'アルゼンチン時間'),
    'CLT': ('Chile Standard Time', 'チリ標準時'),
    'CLST': ('Chile Summer Time', 'チリ夏時間'),
    
    # その他
    'WAT': ('West Africa Time', '西アフリカ時間'),
    'CAT': ('Central Africa Time', '中央アフリカ時間'),
    'EAT': ('East Africa Time', '東アフリカ時間'),
    'SAST': ('South Africa Standard Time', '南アフリカ標準時'),
    'GST': ('Gulf Standard Time', '湾岸標準時'),
    'AST': ('Atlantic Standard Time', '大西洋標準時'),
    'ADT': ('Atlantic Daylight Time', '大西洋夏時間'),
}


def get_abbr_info(abbr: str) -> dict:
    """略称のフルネームを取得"""
    if abbr in KNOWN_ABBR:
        en, ja = KNOWN_ABBR[abbr]
        return {'en': en, 'ja': ja}
    return {'en': None, 'ja': None}


def correct_dst_for_inverted_tz(tz_name: str, transitions: list, abbr_dict: dict) -> tuple:
    """
    DST判定が反転しているタイムゾーン（アイルランド等）を修正
    Returns: (transitions, abbr_dict, note)
    """
    if tz_name not in DST_INVERTED_TIMEZONES:
        return transitions, abbr_dict, None
    
    config = DST_INVERTED_TIMEZONES[tz_name]
    standard_abbr = config['standard_abbr']
    dst_abbr = config['dst_abbr']
    
    # transitionsのdstフラグを修正
    corrected_transitions = []
    for t in transitions:
        corrected = t.copy()
        if t['abbr'] == standard_abbr:
            corrected['dst'] = False
        elif t['abbr'] == dst_abbr:
            corrected['dst'] = True
        corrected_transitions.append(corrected)
    
    # abbr_dictのdstフラグを修正
    corrected_abbr = {}
    for abbr, info in abbr_dict.items():
        corrected_info = info.copy()
        if abbr == standard_abbr:
            corrected_info['dst'] = False
        elif abbr == dst_abbr:
            corrected_info['dst'] = True
        corrected_abbr[abbr] = corrected_info
    
    note = config['note']
    return corrected_transitions, corrected_abbr, note


def correct_for_ramadan_tz(tz_name: str, transitions: list, abbr_dict: dict) -> tuple:
    """
    ラマダン期間の時計変更タイムゾーン（モロッコ等）を修正
    dst=falseに固定
    """
    if tz_name not in RAMADAN_CLOCK_CHANGE_TIMEZONES:
        return transitions, abbr_dict, None
    
    # transitionsのdstフラグを全てfalseに
    corrected_transitions = []
    for t in transitions:
        corrected = t.copy()
        corrected['dst'] = False
        corrected_transitions.append(corrected)
    
    # abbr_dictのdstフラグを全てfalseに
    corrected_abbr = {}
    for abbr, info in abbr_dict.items():
        corrected_info = info.copy()
        corrected_info['dst'] = False
        corrected_abbr[abbr] = corrected_info
    
    note = RAMADAN_CLOCK_CHANGE_TIMEZONES[tz_name]
    return corrected_transitions, corrected_abbr, note

def validate_timezone_data(tz_name: str, transitions: list, abbr_dict: dict) -> list:
    """
    生成されたデータを検証し、問題があればエラーリストを返す
    """
    errors = []
    
    # 期待パターンがあれば検証
    if tz_name in EXPECTED_DST_PATTERNS:
        expected = EXPECTED_DST_PATTERNS[tz_name]
        std_abbr, dst_abbr, std_offset, dst_offset = expected
        
        # 略称チェック
        if std_abbr and std_abbr not in abbr_dict:
            errors.append(f"Missing expected standard abbr: {std_abbr}")
        if dst_abbr and dst_abbr not in abbr_dict:
            errors.append(f"Missing expected DST abbr: {dst_abbr}")
        
        # オフセットチェック
        offsets_in_data = {t['offset'] for t in transitions}
        if std_offset is not None and std_offset not in offsets_in_data:
            errors.append(f"Missing expected standard offset: {std_offset}")
        if dst_offset is not None and dst_offset not in offsets_in_data:
            errors.append(f"Missing expected DST offset: {dst_offset}")
        
        # DSTフラグチェック
        if std_abbr and std_abbr in abbr_dict:
            if abbr_dict[std_abbr]['dst'] != False:
                errors.append(f"Standard abbr {std_abbr} should have dst=false")
        if dst_abbr and dst_abbr in abbr_dict:
            if abbr_dict[dst_abbr]['dst'] != True:
                errors.append(f"DST abbr {dst_abbr} should have dst=true")
    
    # DSTオフセットが1時間でない場合をチェック
    dst_offsets = [t['offset'] for t in transitions if t['dst']]
    std_offsets = [t['offset'] for t in transitions if not t['dst']]
    if dst_offsets and std_offsets:
        diff = abs(dst_offsets[0] - std_offsets[0])
        if diff != 3600:  # 1時間 = 3600秒
            errors.append(f"Non-standard DST offset: {diff//60} minutes")
    
    return errors


def get_timezone_info(tz_name: str) -> tuple:
    """
    指定したタイムゾーンの遷移データと略称情報を生成
    過去1年から将来3年までの期間全体を分析
    
    Returns: (transitions, abbr_info, change_info)
        transitions: [
            {
                "start": timestamp_ms,
                "end": timestamp_ms,
                "offset": offset_seconds,
                "abbr": "CET",
                "dst": false
            }, ...
        ]
        abbr_info: {
            "CET": {"en": "Central European Time", "ja": "中央ヨーロッパ時間", "dst": false},
            "CEST": {"en": "Central European Summer Time", "ja": "中央ヨーロッパ夏時間", "dst": true}
        }
        change_info: {
            "has_dst": bool,
            "has_tz_change": bool,  # DST以外のタイムゾーン変更があるか
            "changes": ["2025-01-01: UTC+9 (JST) -> UTC+8 (PST)"]  # 変更履歴（あれば）
        }
    """
    try:
        tz = pytz.timezone(tz_name)
        now = datetime.utcnow()
        
        # 期間設定：過去1年から将来3年
        start_date = datetime(now.year - YEARS_PAST, 1, 1, 0, 0, 0)
        end_date = datetime(now.year + YEARS_FUTURE, 12, 31, 23, 59, 59)
        
        # pytzの遷移時刻を取得
        transitions = getattr(tz, '_utc_transition_times', None)
        
        if not transitions:
            # DSTなしのタイムゾーン：期間全体で1つのエントリ
            dt = tz.localize(datetime(now.year, 6, 15, 12, 0, 0))
            offset = dt.utcoffset().total_seconds()
            abbr = dt.strftime('%Z')
            abbr_info_data = get_abbr_info(abbr)
            
            transition_data = [{
                "start": int(calendar.timegm(start_date.timetuple()) * 1000),
                "end": int(calendar.timegm(end_date.timetuple()) * 1000),
                "offset": int(offset),
                "abbr": abbr,
                "dst": False
            }]
            
            abbr_result = {
                abbr: {"en": abbr_info_data['en'], "ja": abbr_info_data['ja'], "dst": False}
            }
            
            change_info = {
                "has_dst": False,
                "has_tz_change": False,
                "changes": []
            }
            
            return transition_data, abbr_result, change_info
        
        # 期間内の遷移を抽出
        relevant_transitions = []
        for i, t in enumerate(transitions):
            if t is None:
                continue
            if start_date <= t <= end_date:
                relevant_transitions.append(t)
        
        # 遷移がない場合
        if not relevant_transitions:
            dt = tz.localize(datetime(now.year, 6, 15, 12, 0, 0))
            offset = dt.utcoffset().total_seconds()
            abbr = dt.strftime('%Z')
            is_dst = bool(dt.dst() and dt.dst().total_seconds() > 0)
            abbr_info_data = get_abbr_info(abbr)
            
            transition_data = [{
                "start": int(calendar.timegm(start_date.timetuple()) * 1000),
                "end": int(calendar.timegm(end_date.timetuple()) * 1000),
                "offset": int(offset),
                "abbr": abbr,
                "dst": is_dst
            }]
            
            abbr_result = {
                abbr: {"en": abbr_info_data['en'], "ja": abbr_info_data['ja'], "dst": is_dst}
            }
            
            change_info = {
                "has_dst": is_dst,
                "has_tz_change": False,
                "changes": []
            }
            
            return transition_data, abbr_result, change_info
        
        # 遷移データを構築
        result = []
        abbr_dst_values = {}  # 略称ごとのDST値を収集（後でabbr_dictを構築）
        standard_offsets = set()  # 標準時のオフセットを収集（タイムゾーン変更検出用）
        changes = []  # タイムゾーン変更履歴
        prev_standard_offset = None
        prev_standard_abbr = None
        
        # 最初の期間：start_date から最初の遷移まで
        first_transition = relevant_transitions[0]
        dt_before = pytz.utc.localize(start_date).astimezone(tz)
        offset_before = dt_before.utcoffset().total_seconds()
        abbr_before = dt_before.strftime('%Z')
        is_dst_before = bool(dt_before.dst() and dt_before.dst().total_seconds() > 0)
        
        result.append({
            "start": int(calendar.timegm(start_date.timetuple()) * 1000),
            "end": int(calendar.timegm(first_transition.timetuple()) * 1000),
            "offset": int(offset_before),
            "abbr": abbr_before,
            "dst": is_dst_before
        })
        
        # abbr辞書に追加（DST値を収集）
        if abbr_before not in abbr_dst_values:
            abbr_dst_values[abbr_before] = set()
        abbr_dst_values[abbr_before].add(is_dst_before)
        
        # 標準時オフセットを収集
        if not is_dst_before:
            standard_offsets.add(int(offset_before))
            prev_standard_offset = int(offset_before)
            prev_standard_abbr = abbr_before
        
        # 中間の期間：各遷移間
        for i in range(len(relevant_transitions)):
            transition_time = relevant_transitions[i]
            
            # 遷移直後の情報を取得
            dt_after = pytz.utc.localize(transition_time + timedelta(seconds=1)).astimezone(tz)
            offset_after = dt_after.utcoffset().total_seconds()
            abbr_after = dt_after.strftime('%Z')
            is_dst_after = bool(dt_after.dst() and dt_after.dst().total_seconds() > 0)
            
            # 次の遷移または終了日時
            if i + 1 < len(relevant_transitions):
                next_end = relevant_transitions[i + 1]
            else:
                next_end = end_date
            
            result.append({
                "start": int(calendar.timegm(transition_time.timetuple()) * 1000),
                "end": int(calendar.timegm(next_end.timetuple()) * 1000),
                "offset": int(offset_after),
                "abbr": abbr_after,
                "dst": is_dst_after
            })
            
            # abbr辞書に追加（DST値を収集）
            if abbr_after not in abbr_dst_values:
                abbr_dst_values[abbr_after] = set()
            abbr_dst_values[abbr_after].add(is_dst_after)
            
            # 標準時オフセットの変更を検出（タイムゾーン変更）
            if not is_dst_after:
                if prev_standard_offset is not None and int(offset_after) != prev_standard_offset:
                    # タイムゾーン変更を検出
                    change_date = transition_time.strftime('%Y-%m-%d')
                    old_offset_str = f"UTC{prev_standard_offset/3600:+.0f}" if prev_standard_offset % 3600 == 0 else f"UTC{prev_standard_offset/3600:+.1f}"
                    new_offset_str = f"UTC{offset_after/3600:+.0f}" if offset_after % 3600 == 0 else f"UTC{offset_after/3600:+.1f}"
                    changes.append(f"{change_date}: {old_offset_str} ({prev_standard_abbr}) -> {new_offset_str} ({abbr_after})")
                
                standard_offsets.add(int(offset_after))
                prev_standard_offset = int(offset_after)
                prev_standard_abbr = abbr_after
        
        # abbr_dictを構築（DST値がtrue/falseの両方ある場合はNone）
        abbr_dict = {}
        dst_abolished = False
        for abbr, dst_values in abbr_dst_values.items():
            abbr_info_data = get_abbr_info(abbr)
            if len(dst_values) > 1:
                # 同じ略称でDST値がtrue/falseの両方 = DST廃止
                abbr_dict[abbr] = {"en": abbr_info_data['en'], "ja": abbr_info_data['ja'], "dst": None}
                dst_abolished = True
            else:
                abbr_dict[abbr] = {"en": abbr_info_data['en'], "ja": abbr_info_data['ja'], "dst": list(dst_values)[0]}
        
        # 変更情報を構築
        has_dst = any(info['dst'] == True for info in abbr_dict.values())
        has_tz_change = len(standard_offsets) > 1
        
        if dst_abolished:
            changes.append("DST abolished during this period")
        
        change_info = {
            "has_dst": has_dst,
            "has_tz_change": has_tz_change,
            "changes": changes
        }
        
        return result, abbr_dict, change_info
        
    except Exception as e:
        # エラー情報を返す（printしない）
        return [], {}, {
            "has_dst": False,
            "has_tz_change": False,
            "changes": [],
            "error": str(e)
        }


def save_timezone_transitions(tz_name: str, transitions: list):
    """タイムゾーン遷移データを個別ファイルに保存"""
    if not transitions:
        return
    
    # ディレクトリ構造を維持: Europe/Andorra -> Europe/Andorra.json
    output_file = TRANSITIONS_DIR / f"{tz_name}.json"
    output_file.parent.mkdir(parents=True, exist_ok=True)
    
    with open(output_file, 'w', encoding='utf-8') as f:
        json.dump({tz_name: transitions}, f, ensure_ascii=False)


def main():
    if not INPUT_FILE.exists():
        print(f"Error: {INPUT_FILE} not found")
        return
    
    with open(INPUT_FILE, 'r', encoding='utf-8') as f:
        timezones = json.load(f)
    
    enriched = {}
    transition_count = 0
    tz_changes_list = []        # タイムゾーン変更があるゾーン
    special_cases_list = []     # 特殊ルールがあるゾーン（要レビュー）
    exception_handled_list = [] # 例外処理を適用したゾーン（要レビュー）
    errors_list = []            # 例外エラーが発生したゾーン
    
    for tz_name, data in timezones.items():
        # 遷移データと略称情報を一括取得
        transitions, abbr, change_info = get_timezone_info(tz_name)
        
        # 例外エラーチェック
        if 'error' in change_info:
            errors_list.append({
                "timezone": tz_name,
                "error": change_info['error']
            })
            continue
        
        # DST反転タイムゾーンの修正（アイルランド等）
        transitions, abbr, inverted_note = correct_dst_for_inverted_tz(tz_name, transitions, abbr)
        
        # ラマダン期間の時計変更タイムゾーンの修正（モロッコ等）
        transitions, abbr, ramadan_note = correct_for_ramadan_tz(tz_name, transitions, abbr)
        
        # 例外処理を適用した場合はレビューリストに追加
        exception_note = inverted_note or ramadan_note
        if exception_note:
            exception_handled_list.append({
                "timezone": tz_name,
                "note": exception_note,
                "abbr": abbr
            })
        
        # データ検証（予定通りでない = 特殊ケース）
        unexpected = validate_timezone_data(tz_name, transitions, abbr)
        if unexpected:
            special_cases_list.append({
                "timezone": tz_name,
                "reason": unexpected,
                "abbr": abbr,
                "transitions_count": len(transitions)
            })
        
        # notesを構築
        notes = exception_note  # 例外処理のnoteを使用
        if not notes and change_info['has_tz_change'] and change_info['changes']:
            notes = "; ".join(change_info['changes'])
            tz_changes_list.append({
                "timezone": tz_name,
                "changes": change_info['changes'],
                "has_dst": change_info['has_dst']
            })
        
        # has_dstを再計算（修正後の値を使用）
        has_dst = any(info['dst'] for info in abbr.values())
        
        enriched[tz_name] = {
            **data,
            'abbr': abbr,
            'has_dst': has_dst,
            'has_tz_change': change_info['has_tz_change'],
            'region_ja': None,
            'dst_period': None,
            'notes': notes,
        }
        
        # 遷移データを保存
        if transitions:
            save_timezone_transitions(tz_name, transitions)
            transition_count += 1
    
    # 出力
    OUTPUT_FILE.parent.mkdir(parents=True, exist_ok=True)
    with open(OUTPUT_FILE, 'w', encoding='utf-8') as f:
        json.dump(enriched, f, ensure_ascii=False, indent=2)
    
    # レビューファイル（1つに統合）
    review_data = {}
    if tz_changes_list:
        review_data['tz_changes'] = tz_changes_list
    if exception_handled_list:
        review_data['exception_handled'] = exception_handled_list
    if special_cases_list:
        review_data['special_cases'] = special_cases_list
    if errors_list:
        review_data['errors'] = errors_list
    
    if review_data:
        review_file = SCRIPT_DIR / "data" / "output" / "review.json"
        with open(review_file, 'w', encoding='utf-8') as f:
            json.dump(review_data, f, ensure_ascii=False, indent=2)
    
    # サマリー
    print(f"Done: {len(enriched)} tz, {transition_count} trans, {len(tz_changes_list)} changes, {len(exception_handled_list)} handled, {len(special_cases_list)} special, {len(errors_list)} errors")


if __name__ == "__main__":
    main()
