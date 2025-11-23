import json
import csv
from pathlib import Path

# パスの設定
script_dir = Path(__file__).parent
data_dir = script_dir / 'data'
locations_dir = data_dir / 'locations'
output_dir = data_dir / 'new_locations'
search_file = data_dir / 'locations' / 'search.json'
states_file = data_dir / 'TState.tsv'
countries_file = data_dir / 'TWorld.tsv'

def load_country_data() :
    """
    TSVファイルから州データを読み込み、Alpha2をキーとする辞書を作成

    Args:
        countries_file: TSVファイルのパス

    Returns:
        Alpha2 Country code をキーとする辞書
    """
    country_dict = {}

    with open(countries_file, 'r', encoding='utf-8') as f:
        reader = csv.DictReader(f, delimiter='\t')

        for row in reader:
            # Country+Codeをキーとする (例: AR + BA = 'AR-BA')
            key = row['Alpha2']
            country_dict[key] = {
                'name': row['ShortName'],
                'name_en': row['NameE'],
            }
    return country_dict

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

def save_location_data(location_data):
    path = output_dir / f'{location_data["id"]}.json'
    # 親ディレクトリを作成 (exist_ok=Trueで既存でもエラーにしない)
    path.parent.mkdir(parents=True, exist_ok=True)
    with open(path, 'w', encoding='utf-8') as f:
        json.dump(location_data, f, ensure_ascii=False, indent=2)

def load_search_data() :
    """search.jsonを読み込む"""
    with open(search_file, 'r', encoding='utf-8') as f:
        data = json.load(f)
    return data

def load_location_file(location_id) :
    """個別のロケーションファイルを読み込む

    Args:
        location_id: "Africa/El_Aaiun" のようなタイムゾーンID

    Returns:
        JSONデータ、ファイルが存在しない場合はNone
    """
    file_path = locations_dir / f"{location_id}.json"
    with open(file_path, 'r', encoding='utf-8') as f:
        return json.load(f)

def main():
    country_dict = load_country_data()
    state_dict = load_state_data()
    search_data = load_search_data()
    for search_info in search_data:
        id = search_info['id']
        data = load_location_file(id)
        country_code = data['country_code']
        state_name = data.get('state_name', '')
        if state_name:
            state_dict_data = state_dict[f'{country_code}-{state_name}']
            state_name = state_dict_data['title']
            state_name_en = state_dict_data['title_en']
        else:
            state_name = ''
            state_name_en = ''

        new_location_data = {
            "id": id,
            "name": data['name'],
            "name_en": data['name_en'],
            "timezone": data['timezone'],
            "country_code": country_code,
            "country_name": data.get('country_name', ''),
            "country_name_en": country_dict[country_code]['name_en'],
            "state_name": state_name,
            "state_name_en": state_name_en,
            "lat": data.get('lat', 0.0),
            "lon": data.get('lon', 0.0),
            "note1": data.get('note1', ''),
            "note2": data.get('note2', ''),
            "note3": data.get('note3', ''),
        }
        save_location_data(new_location_data)

if __name__ == "__main__":
    main()