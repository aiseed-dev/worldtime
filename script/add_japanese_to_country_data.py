import json
import csv
import os


def load_country_names_from_tsv(tsv_file):
    """TSVファイルから国コードと日本語名のマッピングを作成"""
    country_names = {}

    with open(tsv_file, 'r', encoding='utf-8') as f:
        reader = csv.DictReader(f, delimiter='\t')
        for row in reader:
            alpha2 = row['Alpha2'].strip()
            short_name = row['ShortName'].strip()
            if alpha2 and short_name:
                country_names[alpha2] = short_name

    return country_names


def update_country_files_with_japanese_names(
        tsv_file='data/countries.tsv',
        country_dir='data/country'
):
    """各国の個別JSONファイルに日本語名を追加"""

    print("TSVファイルを読み込み中...")
    country_names_ja = load_country_names_from_tsv(tsv_file)
    print(f"  {len(country_names_ja)}件の日本語国名を読み込みました")

    # countries_list.jsonから国コードのリストを取得
    list_file = os.path.join(country_dir, 'countries_list.json')
    with open(list_file, 'r', encoding='utf-8') as f:
        countries_list = json.load(f)

    print(f"\n{len(countries_list)}カ国のJSONファイルを更新中...")
    print("=" * 60)

    matched = 0
    not_matched = []
    updated_files = []

    for country in countries_list:
        country_code = country['country_code']
        country_file = os.path.join(country_dir, f'{country_code}.json')

        # 国別JSONファイルを読み込む
        try:
            with open(country_file, 'r', encoding='utf-8') as f:
                country_data = json.load(f)

            # 日本語名を追加
            if country_code in country_names_ja:
                ja_name = country_names_ja[country_code]
                country_data['name_ja'] = ja_name

                # 保存
                with open(country_file, 'w', encoding='utf-8') as f:
                    json.dump(country_data, f, ensure_ascii=False, indent=2)

                matched += 1
                updated_files.append(country_code)
                print(f"✓ {country_code}: {ja_name}")
            else:
                not_matched.append(f"{country_code} ({country_data.get('name_en', 'Unknown')})")
                print(f"⚠ {country_code}: 日本語名が見つかりません")

        except FileNotFoundError:
            print(f"✗ {country_code}: ファイルが見つかりません")
            not_matched.append(f"{country_code} (ファイルなし)")
        except Exception as e:
            print(f"✗ {country_code}: エラー - {e}")

    print("\n" + "=" * 60)
    print(f"結果:")
    print(f"  更新成功: {matched}カ国")
    print(f"  未マッチ: {len(not_matched)}カ国")

    if not_matched:
        print("\n未マッチの国:")
        for nm in not_matched[:20]:  # 最大20件表示
            print(f"    - {nm}")
        if len(not_matched) > 20:
            print(f"    ... 他 {len(not_matched) - 20}カ国")

    return matched, not_matched


def update_countries_list_with_japanese_names(
        tsv_file='countries.tsv',
        countries_list_file='data/country/countries_list.json'
):
    """countries_list.jsonに日本語名を追加"""

    print("TSVファイルを読み込み中...")
    country_names_ja = load_country_names_from_tsv(tsv_file)
    print(f"  {len(country_names_ja)}件の日本語国名を読み込みました")

    print("\ncountries_list.jsonを読み込み中...")
    with open(countries_list_file, 'r', encoding='utf-8') as f:
        countries_list = json.load(f)
    print(f"  {len(countries_list)}カ国")

    print("\n日本語名を追加中...")
    matched = 0
    not_matched = []

    for country in countries_list:
        country_code = country['country_code']

        if country_code in country_names_ja:
            country['name_ja'] = country_names_ja[country_code]
            matched += 1
            print(f"  ✓ {country_code}: {country_names_ja[country_code]}")
        else:
            not_matched.append(f"{country_code} ({country['name_en']})")

    print(f"\n結果:")
    print(f"  マッチ: {matched}カ国")
    print(f"  未マッチ: {len(not_matched)}カ国")

    if not_matched:
        print("\n未マッチの国:")
        for nm in not_matched:
            print(f"    - {nm}")

    # 保存
    with open(countries_list_file, 'w', encoding='utf-8') as f:
        json.dump(countries_list, f, ensure_ascii=False, indent=2)

    print(f"\n✓ 保存しました: {countries_list_file}")


def main():
    """メイン処理"""
    import sys

    print("=" * 60)
    print("countries_list.json 日本語名追加ツール")
    print("=" * 60)

    # コマンドライン引数でTSVファイルを指定可能
    tsv_file = sys.argv[1] if len(sys.argv) > 1 else 'data/TWorld.tsv'

    try:
        # update_countries_list_with_japanese_names(tsv_file)
        update_country_files_with_japanese_names(tsv_file, 'data/country')
        print("\n" + "=" * 60)
        print("✓ 完了しました")
        print("=" * 60)
    except FileNotFoundError as e:
        print(f"\nエラー: ファイルが見つかりません - {e}")
    except Exception as e:
        print(f"\nエラー: {e}")
        import traceback
        traceback.print_exc()


if __name__ == '__main__':
    main()