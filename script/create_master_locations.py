import json
import requests
import time
from pathlib import Path
from tqdm import tqdm
import pykakasi

# --- 設定 (変更なし) ---
# ...

# Kakasiオブジェクトを初期化
kks = pykakasi.kakasi()

GEOCODING_API_URL = "https://customer-geocoding-api.open-meteo.com/v1/search?apikey="
INPUT_FILE = Path("data/jtb_cities.json")
OUTPUT_FILE = Path("data/master_locations.json")
REQUEST_DELAY_SECONDS = 0.5


def get_geo_info(city_name: str, country_code: str):
    """
    日本語とローマ字の両方を駆使して、Open-Meteoから最も確からしい地理情報を取得する
    """

    cleaned_city_name = city_name.split('／')[-1]

    # --- 戦略1: まずは日本語で直接検索 ---
    params_ja = {
        "name": cleaned_city_name,
        "count": 5,
        "language": "ja",
        "format": "json",
        "countryCode": country_code
    }

    try:
        response_ja = requests.get(GEOCODING_API_URL, params=params_ja)
        response_ja.raise_for_status()
        data_ja = response_ja.json()

        if data_ja.get("results"):
            # 日本語でヒットした場合、それを最優先で採用
            print(f"\nINFO: '{cleaned_city_name}' が日本語でヒットしました。")
            best_result = data_ja["results"][0]
            return {
                "lat": best_result.get("latitude"),
                "lon": best_result.get("longitude"),
                "timezone": best_result.get("timezone"),
                "country_code": best_result.get("country_code", "").lower()
            }

    except requests.exceptions.RequestException as e:
        print(f"\n警告: 日本語検索中にエラー ({cleaned_city_name}): {e}")
        # エラーが発生しても、次のローマ字検索に進む

    # --- 戦略2: 日本語で失敗した場合、ローマ字で再検索 ---
    print(f"\nINFO: '{cleaned_city_name}' が日本語で見つからなかったため、ローマ字で再検索します。")
    result = kks.convert(cleaned_city_name)
    romaji_city_name = result[0]['hepburn'] if result else cleaned_city_name

    params_en = {
        "name": romaji_city_name,
        "count": 5,
        "language": "en",
        "format": "json"
    }

    try:
        time.sleep(REQUEST_DELAY_SECONDS)  # APIへの負荷を考慮
        response_en = requests.get(GEOCODING_API_URL, params=params_en)
        response_en.raise_for_status()
        data_en = response_en.json()

        if data_en.get("results"):
            best_result = data_en["results"][0]
            return {
                "lat": best_result.get("latitude"),
                "lon": best_result.get("longitude"),
                "timezone": best_result.get("timezone"),
                "country_code": best_result.get("country_code", "").lower()
            }
        else:
            # ローマ字でも失敗
            return None

    except requests.exceptions.RequestException as e:
        print(f"\nAPIリクエストエラー (ローマ字検索) ({cleaned_city_name}): {e}")
        return None


def main():
    """メインの処理"""
    if not INPUT_FILE.exists():
        print(f"エラー: 入力ファイル '{INPUT_FILE}' が見つかりません。")
        return

    with open(INPUT_FILE, 'r', encoding='utf-8') as f:
        jtb_locations = json.load(f)

    master_locations = []
    not_found_locations = []

    print(f"{len(jtb_locations)}件の地点データを処理します...")

    # tqdmを使ってプログレスバーを表示
    for location in tqdm(jtb_locations, desc="Geocoding Progress"):
        city = location.get("city")
        country = location.get("country")
        country_code = location.get("country_code")
        iata_code = location.get("iata_code")

        geo_info = get_geo_info(city, country_code)

        if geo_info:
            # アプリで使いやすい形式の新しいデータを作成
            master_data = {
                "id": f"jtb-{iata_code}",  # JTB由来であることがわかるユニークID
                "name": city,
                "country": country,
                "lat": geo_info["lat"],
                "lon": geo_info["lon"],
                "timezone": geo_info["timezone"],
                "country_code": geo_info["country_code"]
            }
            master_locations.append(master_data)
        else:
            not_found_locations.append(f"{city} ({country})")

        # APIサーバーへの負荷軽減
        time.sleep(REQUEST_DELAY_SECONDS)

    # 最終的なJSONファイルを保存
    with open(OUTPUT_FILE, 'w', encoding='utf-8') as f:
        json.dump(master_locations, f, ensure_ascii=False, indent=2)

    print("\n--- 処理完了 ---")
    print(f"成功: {len(master_locations)}件の地点データを '{OUTPUT_FILE}' に保存しました。")
    if not_found_locations:
        print(f"失敗: {len(not_found_locations)}件の地点が見つかりませんでした:")
        for loc in not_found_locations:
            print(f"  - {loc}")


if __name__ == "__main__":
    main()