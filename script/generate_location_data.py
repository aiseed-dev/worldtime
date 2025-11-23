#!/usr/bin/env python3
"""
generate_location_data.py
LocationDataを生成するスクリプト
場所別時間帯抽出.tsv と countries_list.json から LocationData JSON ファイルを生成します。
既に script/data/locations に存在する場所は除外します。
"""

"""
America/Creston, +49°06', -116°31'
America/Coyhaique, -45°34', -072°04'
Europe/Busingen, +47°42', +008°41'
America/Nuuk, +64°11', -051°44'
Pacific/Kanton, -02°47', -171°43'
Asia/Qostanay, +53°12', +063°37'
Asia/Atyrau, +47°07', +051°56'
America/Bahia_Banderas, +20°48', -105°15'
America/Ciudad_Juarez, +31°44', -106°29'
Europe/Kirov, +58°36', +049°39'
Europe/Astrakhan, +46°21', +048°03'
Europe/Saratov, +51°34', +046°02'
Europe/Ulyanovsk, +54°20', +048°24'
Asia/Barnaul, +53°22', +083°45'
Asia/Tomsk, +56°30', +084°58'
Asia/Khandyga, +62°39'23'', +135°33'14''
Asia/Ust-Nera, +64°33'37'', +143°13'36''
Europe/Kyiv, +50°26', +030°31'
America/North_Dakota/Beulah, +47°15'51'', -101°46'40''
America/Sitka, +57°10'35'', -135°18'07''
America/Metlakatla, +55°07'37'', -131°34'35''
America/Creston クレストン ブリティッシュコロンビア州
America/North_Dakota/Beulah ビューラー ノース・ダコタ州
America/Sitka シトカ アラスカ州
America/Metlakatla メトラカットラ アラスカ州
"""

new_location ={
    "America/Creston": "クレストン",
    "America/Coyhaique": "コジャイケ",
    "Europe/Busingen": "ビュージンゲン",
    "America/Nuuk": "ヌーク",
    "Pacific/Kanton": "カントン島",
    "Asia/Qostanay": "コスタナイ",
    "Asia/Atyrau": "アティラウ",
    "America/Bahia_Banderas": "バジェ・デ・バンデラス",
    "America/Ciudad_Juarez": "シウダードファレス",
    "Europe/Kirov": "キーロフ",
    "Europe/Astrakhan": "アストラハン",
    "Europe/Saratov": "サラトフ",
    "Europe/Ulyanovsk": "ウリヤノフスク",
    "Asia/Barnaul": "バルナウル",
    "Asia/Tomsk": "トムスク",
    "Asia/Khandyga": "ハンドゥイガ",
    "Asia/Ust-Nera": "ウスチ・ネラ",
    "Europe/Kyiv": "キーウ",
    "America/North_Dakota/Beulah": "ビューラー",
    "America/Sitka": "シトカ",
    "America/Metlakatla": "メトラカットラ"
}

import json
import csv
from pathlib import Path

# パスの設定
script_dir = Path(__file__).parent
data_dir = script_dir / 'data'
tsv_file = data_dir / '場所別時間帯抽出.tsv'
countries_file = data_dir / 'country' / 'countries_list.json'
states_file = data_dir / 'TState.tsv'
existing_locations_dir = data_dir / 'locations'
output_dir = data_dir / 'generated_locations'
new_output_dir = data_dir / 'new_locations'


def parse_coordinates(coords: str):
    """
    ISO 6709形式の座標文字列を小数形式の緯度・経度に変換

    Args:
        coordinates: 座標文字列 (例: "+3503+13941" または "+3503020+1394137")

    Returns:
        (lat, lon) のタプル (例: (35.05, 139.69))
    """

    if len(coords) == 11:
        # 度分形式: ±DDMM±DDDMM
        lat_sign = 1 if coords[0] == '+' else -1
        lat_deg = int(coords[1:3])
        lat_min = int(coords[3:5])

        lon_sign = 1 if coords[5] == '+' else -1
        lon_deg = int(coords[6:9])
        lon_min = int(coords[9:11])

        lat = lat_sign * (lat_deg + lat_min / 60.0)
        lon = lon_sign * (lon_deg + lon_min / 60.0)

    else:
        # 度分秒形式: ±DDMMSS±DDDMMSS
        lat_sign = 1 if coords[0] == '+' else -1
        lat_deg = int(coords[1:3])
        lat_min = int(coords[3:5])
        lat_sec = int(coords[5:7])

        lon_sign = 1 if coords[7] == '+' else -1
        lon_deg = int(coords[8:11])
        lon_min = int(coords[11:13])
        lon_sec = int(coords[13:15])

        lat = lat_sign * (lat_deg + lat_min / 60.0 + lat_sec / 3600.0)
        lon = lon_sign * (lon_deg + lon_min / 60.0 + lon_sec / 3600.0)

    # 小数点以下を適切な桁数に丸める
    lat = round(lat, 6)
    lon = round(lon, 6)
    return lat, lon

def save_location_data(location_data, directory=output_dir):
    path = directory / f'{location_data["id"]}.json'
    # 親ディレクトリを作成 (exist_ok=Trueで既存でもエラーにしない)
    path.parent.mkdir(parents=True, exist_ok=True)
    with open(path, 'w', encoding='utf-8') as f:
        json.dump(location_data, f, ensure_ascii=False, indent=2)


def create_location_data(country_code, timezone_dict, state_dict):
    path = data_dir / 'country' / f'{country_code}.json'
    with open(path, 'r', encoding='utf-8') as f:
        country_data = json.load(f)
        for country_timezone in country_data['timezones']:
            for timezone in country_timezone['timezones']:
                name = timezone['name']
                name_en = name.split('/', )[-1].replace('_', ' ')
                location_path = existing_locations_dir / f'{name}.json'
                if location_path.exists():
                    # print (name, 'already exists')
                    continue
                try:
                    tsv_data = timezone_dict[name]
                except KeyError:
                    coordinates = timezone['coordinates']
                    lat, lon = parse_coordinates(coordinates)
                    location_data = {
                        'id': name,
                        'name': new_location[name],
                        'name_en': name_en,
                        'timezone': name,
                        'country_code': country_code,
                        'country_name': country_data['name_ja'],
                        'country_name_en': country_data['name_en'],
                        'state_name': "",
                        'state_name_en': "",
                        'lat': lat,
                        'lon': lon,
                        'note1': '',
                        'note2': '',
                        'note3': ''
                    }
                    save_location_data(location_data)

                    continue

                state_code = tsv_data['state']
                key = f"{country_code}-{state_code}"
                if key in state_dict:
                    state_data = state_dict[key]
                    state_name = state_data['title']
                    state_name_en = state_data['title_en']
                else:
                    state_name = ""
                    state_name_en = ""
                location_data = {
                    'id': name,
                    'name': tsv_data['name'],
                    'name_en': name_en,
                    'timezone': name,
                    'country_code': country_code,
                    'country_name': country_data['name_ja'],
                    'country_name_en': country_data['name_en'],
                    'state_name': state_name,
                    'state_name_en': state_name_en,
                    'lat': float(tsv_data['lat']) if tsv_data['lat'] else 0.0,
                    'lon': float(tsv_data['lng']) if tsv_data['lng'] else 0.0,
                    'note1': '',
                    'note2': '',
                    'note3': ''
                }
                save_location_data(location_data)


def load_timezone_data() :
    """
    TSVファイルから場所別時間帯データを読み込み、場所をキーとする辞書を作成
        
    Returns:
        場所(timezone)をキーとする辞書
        例: {
            'Africa/Abidjan': {
                'alpha2': 'CI',
                'state': '',
                'name': 'アビジャン',
                'wikipedia': 'アビジャン',
                'timezone': 'Africa/Abidjan',
                'country_display': '1',
                'lat': 5.31667,
                'lng': -4.03333,
                'area_note': ''
            },
            ...
        }
    """
    timezone_dict = {}
    
    with open(tsv_file, 'r', encoding='utf-8') as f:
        reader = csv.DictReader(f, delimiter='\t')
        
        for row in reader:
            location = row['場所']
            
            # 数値フィールドの変換（空文字列対応）
            lat = float(row['lat']) if row['lat'].strip() else None
            lng = float(row['lng']) if row['lng'].strip() else None
            country_display = int(row['国別表示']) if row['国別表示'].strip() else None
            
            timezone_dict[location] = {
                'alpha2': row['alpha2'],
                'state': row['state'],
                'name': row['名前'],
                'wikipedia': row['wikipedia'],
                'timezone': row['時間帯'],
                'country_display': country_display,
                'lat': lat,
                'lng': lng,
                'area_note': row['area備考']
            }
    
    return timezone_dict


def load_state_data() :
    """
    TSVファイルから州データを読み込み、Country+Codeをキーとする辞書を作成

    Args:
        tsv_file_path: TSVファイルのパス

    Returns:
        Country+Code (例: 'AR-BA') をキーとする辞書
    """
    state_dict = {}

    with open(states_file, 'r', encoding='utf-8') as f:
        reader = csv.DictReader(f, delimiter='\t')

        for row in reader:
            # Country+Codeをキーとする (例: AR + BA = 'AR-BA')
            key = f"{row['Country']}-{row['Code']}"

            state_dict[key] = {
                'country': row['Country'],
                'code': row['Code'],
                'title_en': row['Title'],
                'wikipedia': row['Wikipedia'],
                'title': row['Titlej'],
                'timezone': row['Timezone']
            }

    return state_dict


def main():
    
    # 出力ディレクトリを作成
    output_dir.mkdir(exist_ok=True)
    
    # 場所別時間帯抽出.tsvから辞書データを作成
    timezone_dict = load_timezone_data()
    # 州名データの辞書
    state_dict = load_state_data()
    
    # 国の一覧リスト country/countries_list.json の読み込み
    with open(countries_file, 'r', encoding='utf-8') as f:
        countries = json.load(f)
        #順番に処理する
        for country in countries:
            country_code = country['country_code']
            create_location_data(country_code, timezone_dict, state_dict)


if __name__ == '__main__':
    main()
