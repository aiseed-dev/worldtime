import json
from pathlib import Path

# パスの設定
script_dir = Path(__file__).parent
data_dir = script_dir / 'data'
country_dir = data_dir / 'country'
output_dir = data_dir / 'new_ country'
list_file = country_dir / 'countries_list.json'

def load_country_data(id):
    """国別のタイムゾーン情報を読み込む"""
    path = country_dir / f'{id}.json'
    with open(path, 'r', encoding='utf-8') as f:
        data = json.load(f)
    return data

def load_list_data() :
    """countries_list.jsonを読み込む"""
    with open(list_file, 'r', encoding='utf-8') as f:
        data = json.load(f)
    return data

def main():
    list_data = load_list_data()
    for country in list_data:
        country_data = load_country_data(country['country_code'])
        if len(country_data['timezones']) > 1:
            print(f"{country['name_ja']} ({country['country_code']}): {len(country_data['timezones'])}個のタイムゾーン")

if __name__ == "__main__":
    main()