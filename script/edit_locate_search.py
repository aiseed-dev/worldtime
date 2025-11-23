import json
from pathlib import Path

# パスの設定
script_dir = Path(__file__).parent
data_dir = script_dir / 'data'
locations_dir = data_dir / 'locations'
search_file = locations_dir / 'search.json'
new_search_file = locations_dir / 'new_search.json'

def save_search_data(new_search_data, path):
    with open(path, 'w', encoding='utf-8') as f:
        json.dump(new_search_data, f, ensure_ascii=False, indent=2)

def save_location_data(location_data):
    path = locations_dir / f'{location_data["id"]}.json'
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
    search_data = load_search_data()
    for search_info in search_data:
        id = search_info['id']
        data = load_location_file(id)
        name_en = data['name_en']
        if '_' in name_en:
            name_en = name_en.replace('_', ' ')
            data['name_en'] = name_en
            save_location_data(data)
        search_info['name_en'] = name_en
        search_info['country_name_en'] = data['country_name_en']

    save_search_data(search_data, new_search_file)

if __name__ == "__main__":
    main()