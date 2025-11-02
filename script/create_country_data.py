import json
import requests
from datetime import datetime, timedelta
import pytz
import os


def download_file(url):
    """ファイルをダウンロード"""
    response = requests.get(url)
    response.raise_for_status()
    return response.text


def parse_iso3166():
    """国コードと英語名のマッピングを作成"""
    url = 'https://raw.githubusercontent.com/eggert/tz/main/iso3166.tab'
    content = download_file(url)

    country_names = {}
    for line in content.split('\n'):
        if line.startswith('#') or not line.strip():
            continue
        parts = line.split('\t')
        if len(parts) >= 2:
            country_names[parts[0].strip()] = parts[1].strip()

    return country_names


def parse_zone_tab():
    """zone.tabをパース（国コード情報含む）"""
    url = 'https://raw.githubusercontent.com/eggert/tz/main/zone.tab'
    content = download_file(url)

    timezones = []
    for line in content.split('\n'):
        if line.startswith('#') or not line.strip():
            continue

        parts = line.split('\t')
        if len(parts) < 3:
            continue

        country_code = parts[0].strip()
        coordinates = parts[1].strip()
        timezone = parts[2].strip()
        comment = parts[3].strip() if len(parts) > 3 else ''

        timezones.append({
            'country_code': country_code,
            'coordinates': coordinates,
            'timezone': timezone,
            'comment': comment
        })

    return timezones


def get_timezone_info(timezone_name):
    """
    タイムゾーンの詳細情報を取得
    offset（配列）, hasDst, end, next_end
    """
    try:
        tz = pytz.timezone(timezone_name)
        now = datetime.now()

        # 現在から1年間のオフセットを収集
        offsets = set()
        check_date = now
        end_date = now + timedelta(days=365)

        while check_date < end_date:
            dt = tz.localize(datetime(check_date.year, check_date.month, check_date.day, 12, 0))
            offset_ms = int(dt.utcoffset().total_seconds() * 1000)
            offsets.add(offset_ms)
            check_date += timedelta(days=7)

        # 現在の情報
        dt_now = tz.localize(now)
        current_dst = bool(dt_now.dst())

        # 次の変更（end）と次の次の変更（next_end）を探す
        end_ms = None
        next_end_ms = None
        next_dst = None

        check_date = now
        max_check = now + timedelta(days=3 * 365)

        transitions = []
        prev_offset = int(dt_now.utcoffset().total_seconds() * 1000)
        prev_dst = current_dst

        while check_date < max_check:
            dt = tz.localize(datetime(check_date.year, check_date.month, check_date.day, 12, 0))
            offset_ms = int(dt.utcoffset().total_seconds() * 1000)
            dst = bool(dt.dst())

            if offset_ms != prev_offset or dst != prev_dst:
                # 変更を検出 - dtから正しくtimestampを取得
                transitions.append({
                    'time': int(dt.timestamp() * 1000),
                    'dst': dst
                })
                prev_offset = offset_ms
                prev_dst = dst

                if len(transitions) == 1:
                    next_dst = dst

                if len(transitions) >= 2:
                    break

            check_date += timedelta(days=1)

        if len(transitions) >= 1:
            end_ms = transitions[0]['time']
        if len(transitions) >= 2:
            next_end_ms = transitions[1]['time']

        # hasDst: 複数のオフセットがある = サマータイムあり
        has_dst = len(offsets) > 1

        return {
            'offset': sorted(list(offsets)),
            'hasDst': has_dst,
            'end': end_ms,
            'next_end': next_end_ms
        }

    except Exception as e:
        print(f"  警告: {timezone_name} の情報取得に失敗: {e}")
        return None


def timezone_signature(info):
    """タイムゾーン情報を比較用のタプルに変換"""
    if info is None:
        return None
    return (
        tuple(info['offset']),
        info['hasDst'],
        info['end'],
        info['next_end']
    )


def group_timezones_by_behavior(timezones):
    """タイムゾーンを挙動でグループ化"""
    groups = []

    for tz in timezones:
        tz_name = tz['timezone']
        print(f"    処理中: {tz_name}")
        info = get_timezone_info(tz_name)

        if info is None:
            groups.append({
                'comment': '',
                'offset': [],
                'hasDst': False,
                'end': None,
                'next_end': None,
                'timezones': [{
                    'name': tz_name,
                    'coordinates': tz['coordinates'],
                    'comment': tz['comment']
                }]
            })
            continue

        sig = timezone_signature(info)

        # 既存のグループに追加できるか探す
        found = False
        for group in groups:
            group_sig = (
                tuple(group['offset']),
                group['hasDst'],
                group['end'],
                group['next_end']
            )
            if sig == group_sig:
                # 同じグループに追加
                group['timezones'].append({
                    'name': tz_name,
                    'coordinates': tz['coordinates'],
                    'comment': tz['comment']
                })
                found = True
                print(f"      → 既存グループに追加")
                break

        if not found:
            # 新しいグループを作成
            groups.append({
                'comment': '',
                'offset': info['offset'],
                'hasDst': info['hasDst'],
                'end': info['end'],
                'next_end': info['next_end'],
                'timezones': [{
                    'name': tz_name,
                    'coordinates': tz['coordinates'],
                    'comment': tz['comment']
                }]
            })
            print(f"      → 新規グループ作成 (hasDst={info['hasDst']})")

    return groups


def create_country_files(output_dir='country'):
    """国別ファイルと検索用ファイルを作成"""

    os.makedirs(output_dir, exist_ok=True)

    print("データをダウンロード中...")

    country_names = parse_iso3166()
    all_timezones = parse_zone_tab()
    print(f"全タイムゾーン数 (zone.tab): {len(all_timezones)}")

    all_countries = set([tz['country_code'] for tz in all_timezones])
    countries_list = []

    for idx, country_code in enumerate(sorted(all_countries), 1):
        print(f"\n処理中 ({idx}/{len(all_countries)}): {country_code}")

        country_timezones = [
            tz for tz in all_timezones
            if tz['country_code'] == country_code
        ]

        if not country_timezones:
            continue

        print(f"  タイムゾーン数: {len(country_timezones)}")

        grouped_timezones = group_timezones_by_behavior(country_timezones)

        print(f"  グループ数: {len(grouped_timezones)}")
        for i, group in enumerate(grouped_timezones, 1):
            offset_str = ', '.join([f"{o / 3600000:.1f}h" for o in group['offset']])
            print(f"    グループ{i}: offset=[{offset_str}], hasDst={group['hasDst']}, "
                  f"{len(group['timezones'])}個のタイムゾーン")

        country_data = {
            'country_code': country_code,
            'name_en': country_names.get(country_code, country_code),
            'name_ja': '',
            'country_comment': '',
            'timezones': grouped_timezones
        }

        country_file = os.path.join(output_dir, f'{country_code}.json')
        with open(country_file, 'w', encoding='utf-8') as f:
            json.dump(country_data, f, ensure_ascii=False, indent=2)

        countries_list.append({
            'country_code': country_code,
            'name_en': country_names.get(country_code, country_code),
            'name_ja': ''
        })

    list_file = os.path.join(output_dir, 'countries_list.json')
    with open(list_file, 'w', encoding='utf-8') as f:
        json.dump(countries_list, f, ensure_ascii=False, indent=2)

    print(f"\n{'=' * 60}")
    print(f"作成完了:")
    print(f"  - 国別ファイル総数: {len(countries_list)}個")
    print(f"  - 検索用ファイル: {list_file}")
    print(f"  - 出力ディレクトリ: {output_dir}/")


def main():
    """メイン処理"""
    print("国別タイムゾーンファイルを作成中...")
    print("タイムゾーンを挙動（offset配列, hasDst, end, next_end）でグループ化")
    print("=" * 60)

    try:
        create_country_files(output_dir='data/country')

        print("\n" + "=" * 60)
        print("✓ すべてのファイルが正常に作成されました")

    except Exception as e:
        print(f"\nエラーが発生しました: {e}")
        import traceback
        traceback.print_exc()


if __name__ == '__main__':
    main()