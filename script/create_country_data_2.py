import json
import os
from datetime import datetime, timedelta
import pytz


def load_country_file(country_code, input_dir='country'):
    """国別JSONファイルを読み込む"""
    file_path = os.path.join(input_dir, f'{country_code}.json')
    with open(file_path, 'r', encoding='utf-8') as f:
        return json.load(f)


def save_country_file(country_code, data, output_dir='country'):
    """国別JSONファイルを保存"""
    file_path = os.path.join(output_dir, f'{country_code}.json')
    with open(file_path, 'w', encoding='utf-8') as f:
        json.dump(data, f, ensure_ascii=False, indent=2)


def get_timezone_signature(timezone_name):
    """
    タイムゾーンの特徴（シグネチャ）を取得
    現在と次回の変更を含む
    """
    try:
        tz = pytz.timezone(timezone_name)
        now = datetime.now()

        # 現在の情報
        dt_now = tz.localize(now)
        current_offset = dt_now.utcoffset().total_seconds()
        current_dst = bool(dt_now.dst())

        # 次回の変更を探す（1年以内）
        next_transition = None
        next_offset = None
        next_dst = None

        check_date = now
        end_date = now + timedelta(days=365)

        while check_date < end_date:
            dt = tz.localize(datetime(check_date.year, check_date.month, check_date.day, 12, 0))
            offset = dt.utcoffset().total_seconds()
            dst = bool(dt.dst())

            if offset != current_offset or dst != current_dst:
                next_transition = check_date
                next_offset = offset
                next_dst = dst
                break

            check_date += timedelta(days=1)

        return {
            'current_offset': current_offset,
            'current_dst': current_dst,
            'next_transition': next_transition.isoformat() if next_transition else None,
            'next_offset': next_offset,
            'next_dst': next_dst
        }

    except Exception as e:
        print(f"  警告: {timezone_name} の情報取得に失敗: {e}")
        return None


def signatures_match(sig1, sig2):
    """2つのタイムゾーンシグネチャが一致するかチェック"""
    if sig1 is None or sig2 is None:
        return False

    # 現在のオフセットとDSTが一致
    if sig1['current_offset'] != sig2['current_offset']:
        return False
    if sig1['current_dst'] != sig2['current_dst']:
        return False

    # 次回の変更が一致
    # 両方とも変更がない場合
    if sig1['next_transition'] is None and sig2['next_transition'] is None:
        return True

    # 片方だけ変更がある場合は不一致
    if sig1['next_transition'] is None or sig2['next_transition'] is None:
        return False

    # 次回の変更のオフセットとDSTが一致
    if sig1['next_offset'] != sig2['next_offset']:
        return False
    if sig1['next_dst'] != sig2['next_dst']:
        return False

    return True


def migrate_historical_timezones(country_data):
    """
    国レベルのhistorical_timezonesを、
    挙動が一致する現在のタイムゾーンに移動
    """
    timezones = country_data.get('timezones', [])
    historical_tzs = country_data.get('historical_timezones', [])

    if not historical_tzs:
        return country_data, 0

    if not timezones:
        # 現在のタイムゾーンがない場合は移動できない
        return country_data, 0

    print(f"  現在のタイムゾーンのシグネチャを取得中...")

    # 現在のタイムゾーンのシグネチャを取得
    current_signatures = {}
    for tz in timezones:
        tz_name = tz['timezone']
        sig = get_timezone_signature(tz_name)
        if sig:
            current_signatures[tz_name] = sig

    print(f"  過去のタイムゾーンを照合中...")

    # 移動できなかった過去のタイムゾーン
    remaining_historical = []
    moved_count = 0

    for historical_tz in historical_tzs:
        hist_tz_name = historical_tz['timezone']
        hist_sig = get_timezone_signature(hist_tz_name)

        if hist_sig is None:
            # シグネチャが取得できない場合は移動できない
            remaining_historical.append(historical_tz)
            continue

        # 一致する現在のタイムゾーンを探す
        matched = False
        for current_tz in timezones:
            current_tz_name = current_tz['timezone']
            current_sig = current_signatures.get(current_tz_name)

            if signatures_match(hist_sig, current_sig):
                # 一致した！
                current_tz['historical_timezones'].append(historical_tz)
                moved_count += 1
                matched = True
                print(f"    {hist_tz_name} → {current_tz_name}")
                break

        if not matched:
            # 一致する現在のタイムゾーンが見つからない
            remaining_historical.append(historical_tz)

    # 国レベルのhistorical_timezonesを更新
    country_data['historical_timezones'] = remaining_historical

    return country_data, moved_count


def process_all_countries(input_dir='data/country', output_dir='data/country'):
    """全ての国別ファイルを処理"""

    # countries_list.jsonを読み込んで国コードのリストを取得
    list_file = os.path.join(input_dir, 'countries_list.json')
    with open(list_file, 'r', encoding='utf-8') as f:
        countries_list = json.load(f)

    stats = {
        'total_countries': 0,
        'countries_with_migration': 0,
        'total_moved': 0,
        'countries_with_remaining': 0,
        'total_remaining': 0
    }

    print(f"処理開始: {len(countries_list)}カ国")
    print("=" * 60)

    for country in countries_list:
        country_code = country['country_code']
        country_name = country['name_en']

        try:
            # 国別データを読み込む
            country_data = load_country_file(country_code, input_dir)

            # 移動前の過去のタイムゾーン数
            before_count = len(country_data.get('historical_timezones', []))

            if before_count == 0:
                # 処理不要
                continue

            print(f"\n{country_code} ({country_name}):")
            print(f"  過去のタイムゾーン: {before_count}個")

            # 過去のタイムゾーンを移動
            updated_data, moved_count = migrate_historical_timezones(country_data)

            # 移動後の過去のタイムゾーン数
            after_count = len(updated_data.get('historical_timezones', []))

            # 更新されたデータを保存
            save_country_file(country_code, updated_data, output_dir)

            # 統計更新
            stats['total_countries'] += 1
            if moved_count > 0:
                stats['countries_with_migration'] += 1
                stats['total_moved'] += moved_count
            if after_count > 0:
                stats['countries_with_remaining'] += 1
                stats['total_remaining'] += after_count

            # 結果表示
            print(f"  結果: 移動={moved_count}個, 国レベルに残存={after_count}個")

        except FileNotFoundError:
            print(f"警告: {country_code}.json が見つかりません")
            continue
        except Exception as e:
            print(f"エラー: {country_code} の処理中にエラー: {e}")
            import traceback
            traceback.print_exc()
            continue

    print("\n" + "=" * 60)
    print("処理完了")
    print(f"\n統計:")
    print(f"  処理した国: {stats['total_countries']}カ国")
    print(f"  過去のタイムゾーンを移動した国: {stats['countries_with_migration']}カ国")
    print(f"  移動した過去のタイムゾーン総数: {stats['total_moved']}個")
    print(f"  国レベルに残った過去のタイムゾーンがある国: {stats['countries_with_remaining']}カ国")
    print(f"  国レベルに残った過去のタイムゾーン総数: {stats['total_remaining']}個")


def show_example(country_code, input_dir='country'):
    """例として特定の国の変更前後を表示"""
    try:
        country_data = load_country_file(country_code, input_dir)

        print(f"\n{country_code} ({country_data['name_en']}) の処理例:")
        print("=" * 60)

        print("\n変更前:")
        print(f"  現在のタイムゾーン数: {len(country_data['timezones'])}")
        print(f"  国レベルの過去のタイムゾーン数: {len(country_data['historical_timezones'])}")

        # 移動処理
        updated_data, moved_count = migrate_historical_timezones(country_data)

        print("\n変更後:")
        print(f"  移動した過去のタイムゾーン: {moved_count}個")
        print(f"  国レベルに残った過去のタイムゾーン: {len(updated_data['historical_timezones'])}個")

        # 各現在のタイムゾーンの詳細
        print("\n現在のタイムゾーンごとの過去のタイムゾーン:")
        for tz in updated_data['timezones']:
            hist_count = len(tz['historical_timezones'])
            print(f"  {tz['timezone']}: {hist_count}個")
            if hist_count > 0:
                for hist_tz in tz['historical_timezones']:
                    print(f"    - {hist_tz['timezone']}")

        if updated_data['historical_timezones']:
            print("\n国レベルに残った過去のタイムゾーン:")
            for hist_tz in updated_data['historical_timezones']:
                print(f"  - {hist_tz['timezone']} ({hist_tz['comment']})")

    except FileNotFoundError:
        print(f"エラー: {country_code}.json が見つかりません")
    except Exception as e:
        print(f"エラー: {e}")
        import traceback
        traceback.print_exc()


def main():
    """メイン処理"""
    import sys

    print("過去のタイムゾーン移動ツール")
    print("タイムゾーンの挙動（offset, isDst, 次回変更）で照合")
    print("=" * 60)

    # コマンドライン引数をチェック
    if len(sys.argv) > 1:
        # 引数がある場合は例表示モード
        country_code = sys.argv[1].upper()
        show_example(country_code)
    else:
        # 引数がない場合は全国処理モード
        process_all_countries()
        print("\n✓ 処理が完了しました")


if __name__ == '__main__':
    main()