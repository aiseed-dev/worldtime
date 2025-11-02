# extract_jtb_cities.py

from bs4 import BeautifulSoup
import json
import csv

def extract_cities_from_html(html_content):
    """JTBのHTMLから都市情報を抽出"""

    soup = BeautifulSoup(html_content, 'html.parser')

    cities_data = []

    # data-parent属性を持つ要素を全て取得
    city_items = soup.find_all('li', class_='c-selectList_item')

    for item in city_items:
        country = item.get('data-parent', '')
        country_code = item.get('data-countrycode', '')
        cities = item.get('data-children', '').split(',')
        codes = item.get('data-codes', '').split(',')

        # 都市ごとにデータを作成
        for city, code in zip(cities, codes):
            cities_data.append({
                'country': country,
                'country_code': country_code,
                'city': city,
                'iata_code': code
            })

    return cities_data

def save_as_json(data, filename='jtb_cities.json'):
    """JSON形式で保存"""
    with open(filename, 'w', encoding='utf-8') as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
    print(f'✅ JSONファイル保存: {filename}')

def save_as_csv(data, filename='jtb_cities.csv'):
    """CSV形式で保存"""
    with open(filename, 'w', encoding='utf-8', newline='') as f:
        writer = csv.DictWriter(f, fieldnames=['country', 'country_code', 'city', 'city_code'])
        writer.writeheader()
        writer.writerows(data)
    print(f'✅ CSVファイル保存: {filename}')

def print_summary(data):
    """サマリーを表示"""
    countries = set(item['country'] for item in data)
    print(f'\n📊 抽出結果:')
    print(f'  国数: {len(countries)}')
    print(f'  都市数: {len(data)}')
    print(f'\n🌍 国別都市数:')

    from collections import Counter
    country_counts = Counter(item['country'] for item in data)
    for country, count in sorted(country_counts.items(), key=lambda x: -x[1])[:10]:
        print(f'  {country}: {count}都市')

# 使用例
if __name__ == '__main__':
    # HTMLファイルを読み込み
    with open('jtb_cities.html', 'r', encoding='utf-8') as f:
        html_content = f.read()

    # 都市データを抽出
    cities = extract_cities_from_html(html_content)

    # 保存
    save_as_json(cities)
    save_as_csv(cities)

    # サマリー表示
    print_summary(cities)

    # サンプル表示
    print(f'\n📍 最初の5都市:')
    for city in cities[:5]:
        print(f'  {city["country"]} - {city["city"]} ({city["city_code"]})')