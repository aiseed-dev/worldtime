import csv
import json
import os
from pyuca import Collator

dic ={}

def convert_row(row):
    """1行のデータを変換する"""
    r = row['地域別表示']
    if r != '1':
        return None
    id = row['場所']
    name_en = id.split('/')[1]
    converted = {
        # カラム名の変更例
        'id': row['場所'],
        'timezone': row['時間帯'],
        'name': row['名前'],
        'name_en': name_en,
        'country_code': row['alpha2'],
        'country_name': dic[row['alpha2']],
        'state_name': row['state'],
        'lat': float(row['lat']) if row.get('lat') else 0.0,
        'lon': float(row['lng']) if row.get('lng') else 0.0,
        'note1': '',
        'note2': '',
        'note3': '',
    }

    return converted

def tsv_to_json(tsv_file, json_file):
    """国コードファイルを読み込んで辞書に"""
    with open('data/TWorld.tsv', 'r', encoding='utf-8') as f:
        reader = csv.DictReader(f, delimiter='\t')
        for row in reader:
            dic[row['Alpha2']] = row['ShortName']

    """TSVファイルを読み込んで変換してJSON出力"""
    data = []

    # TSVファイルを読み込み
    with open(tsv_file, 'r', encoding='utf-8') as f:
        reader = csv.DictReader(f, delimiter='\t')
        for row in reader:
            # 各行を変換
            converted_row = convert_row(row)
            if converted_row:
                d = converted_row['id'].split('/')
                path = f'data/locations'
                for s in d[:-1]:
                    path += '/'
                    path += s
                os.makedirs(path, exist_ok=True)
                with open(f'data/locations/{converted_row['id']}.json', 'w', encoding='utf-8') as f:
                    json.dump(converted_row, f, ensure_ascii=False, indent=2)
                data.append(
                    {
                        'id': converted_row['id'],
                        'name': converted_row['name'],
                        'country_code': converted_row['country_code'],
                        'country_name': converted_row['country_name'],
                    }
                )

    # JSONファイルに書き込み
    collator = Collator()
    sorted_data = sorted(data, key=lambda x: collator.sort_key(x['name']))

    with open(json_file, 'w', encoding='utf-8') as f:
        json.dump(sorted_data, f, ensure_ascii=False, indent=2)

    print(f'変換完了: {len(data)}行 -> {json_file}')


# 使い方
if __name__ == '__main__':
    tsv_to_json('data/場所別時間帯.tsv', 'data/locations/search.json')