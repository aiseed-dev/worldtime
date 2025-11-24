import json
from pathlib import Path
from pyuca import Collator

# パスの設定
script_dir = Path(__file__).parent
data_dir = script_dir / 'data'
country_dir = data_dir / 'country'
list_file = country_dir / 'countries_list.json'
new_list_file = country_dir / 'new_countries_list.json'

def save_list_data(countries_list_data):
    with open(new_list_file, 'w', encoding='utf-8') as f:
        json.dump(countries_list_data, f, ensure_ascii=False, indent=2)

def load_list_data() :
    """search.jsonを読み込む"""
    with open(list_file, 'r', encoding='utf-8') as f:
        data = json.load(f)
    return data

def main():
    list_data = load_list_data()
    collator = Collator()
    sorted_data = sorted(list_data, key=lambda x: collator.sort_key(x['name_ja']))
    save_list_data(sorted_data)

if __name__ == "__main__":
    main()