#!/usr/bin/env python3
"""
CIA World Factbook の国別地図をダウンロードするスクリプト
https://www.cia.gov/the-world-factbook/static/maps/{FIPS_CODE}-map.jpg

FIPSコードとISO 3166-1 alpha-2コードのマッピングを使用
"""

import json
import os
import requests
from pathlib import Path
import time

# ISO 3166-1 alpha-2 から FIPS 10-4 へのマッピング
# 参考: https://en.wikipedia.org/wiki/List_of_FIPS_country_codes
ISO_TO_FIPS = {
    "AF": "AF", "AL": "AL", "DZ": "AG", "AS": "AQ", "AD": "AN",
    "AO": "AO", "AI": "AV", "AQ": "AY", "AG": "AC", "AR": "AR",
    "AM": "AM", "AW": "AA", "AU": "AS", "AT": "AU", "AZ": "AJ",
    "BS": "BF", "BH": "BA", "BD": "BG", "BB": "BB", "BY": "BO",
    "BE": "BE", "BZ": "BH", "BJ": "BN", "BM": "BD", "BT": "BT",
    "BO": "BL", "BA": "BK", "BW": "BC", "BR": "BR", "IO": "IO",
    "BN": "BX", "BG": "BU", "BF": "UV", "BI": "BY", "KH": "CB",
    "CM": "CM", "CA": "CA", "CV": "CV", "KY": "CJ", "CF": "CT",
    "TD": "CD", "CL": "CI", "CN": "CH", "CX": "KT", "CC": "CK",
    "CO": "CO", "KM": "CN", "CG": "CF", "CD": "CG", "CK": "CW",
    "CR": "CS", "CI": "IV", "HR": "HR", "CU": "CU", "CW": "UC",
    "CY": "CY", "CZ": "EZ", "DK": "DA", "DJ": "DJ", "DM": "DO",
    "DO": "DR", "EC": "EC", "EG": "EG", "SV": "ES", "GQ": "EK",
    "ER": "ER", "EE": "EN", "ET": "ET", "FK": "FK", "FO": "FO",
    "FJ": "FJ", "FI": "FI", "FR": "FR", "GF": "FG", "PF": "FP",
    "GA": "GB", "GM": "GA", "GE": "GG", "DE": "GM", "GH": "GH",
    "GI": "GI", "GR": "GR", "GL": "GL", "GD": "GJ", "GP": "GP",
    "GU": "GQ", "GT": "GT", "GG": "GK", "GN": "GV", "GW": "PU",
    "GY": "GY", "HT": "HA", "VA": "VT", "HN": "HO", "HK": "HK",
    "HU": "HU", "IS": "IC", "IN": "IN", "ID": "ID", "IR": "IR",
    "IQ": "IZ", "IE": "EI", "IM": "IM", "IL": "IS", "IT": "IT",
    "JM": "JM", "JP": "JA", "JE": "JE", "JO": "JO", "KZ": "KZ",
    "KE": "KE", "KI": "KR", "KP": "KN", "KR": "KS", "KW": "KU",
    "KG": "KG", "LA": "LA", "LV": "LG", "LB": "LE", "LS": "LT",
    "LR": "LI", "LY": "LY", "LI": "LS", "LT": "LH", "LU": "LU",
    "MO": "MC", "MK": "MK", "MG": "MA", "MW": "MI", "MY": "MY",
    "MV": "MV", "ML": "ML", "MT": "MT", "MH": "RM", "MQ": "MB",
    "MR": "MR", "MU": "MP", "YT": "MF", "MX": "MX", "FM": "FM",
    "MD": "MD", "MC": "MN", "MN": "MG", "ME": "MJ", "MS": "MH",
    "MA": "MO", "MZ": "MZ", "MM": "BM", "NA": "WA", "NR": "NR",
    "NP": "NP", "NL": "NL", "NC": "NC", "NZ": "NZ", "NI": "NU",
    "NE": "NG", "NG": "NI", "NU": "NE", "NF": "NF", "MP": "CQ",
    "NO": "NO", "OM": "MU", "PK": "PK", "PW": "PS", "PS": "GZ",
    "PA": "PM", "PG": "PP", "PY": "PA", "PE": "PE", "PH": "RP",
    "PN": "PC", "PL": "PL", "PT": "PO", "PR": "RQ", "QA": "QA",
    "RE": "RE", "RO": "RO", "RU": "RS", "RW": "RW", "SH": "SH",
    "KN": "SC", "LC": "ST", "PM": "SB", "VC": "VC", "WS": "WS",
    "SM": "SM", "ST": "TP", "SA": "SA", "SN": "SG", "RS": "RI",
    "SC": "SE", "SL": "SL", "SG": "SN", "SX": "NN", "SK": "LO",
    "SI": "SI", "SB": "BP", "SO": "SO", "ZA": "SF", "GS": "SX",
    "SS": "OD", "ES": "SP", "LK": "CE", "SD": "SU", "SR": "NS",
    "SJ": "SV", "SZ": "WZ", "SE": "SW", "CH": "SZ", "SY": "SY",
    "TW": "TW", "TJ": "TI", "TZ": "TZ", "TH": "TH", "TL": "TT",
    "TG": "TO", "TK": "TL", "TO": "TN", "TT": "TD", "TN": "TS",
    "TR": "TU", "TM": "TX", "TC": "TK", "TV": "TV", "UG": "UG",
    "UA": "UP", "AE": "AE", "GB": "UK", "US": "US", "UM": "UM",
    "UY": "UY", "UZ": "UZ", "VU": "NH", "VE": "VE", "VN": "VM",
    "VG": "VI", "VI": "VQ", "WF": "WF", "EH": "WI", "YE": "YM",
    "ZM": "ZA", "ZW": "ZI",
    # 追加マッピング
    "AX": None,  # オーランド諸島 - 地図なし
    "BL": "TB",  # サン・バルテルミー
    "BQ": None,  # ボネール、シント・ユースタティウスおよびサバ
    "MF": "RN",  # サン・マルタン
    "XK": "KV",  # コソボ
}

def download_map(country_code: str, fips_code: str, output_dir: Path) -> bool:
    """指定された国の地図をダウンロード"""
    url = f"https://www.cia.gov/the-world-factbook/static/maps/{fips_code}-map.jpg"
    output_path = output_dir / f"{country_code}.jpg"
    
    if output_path.exists():
        print(f"  スキップ（既存）: {country_code}")
        return True
    
    try:
        response = requests.get(url, timeout=30)
        if response.status_code == 200:
            output_path.write_bytes(response.content)
            print(f"  ダウンロード成功: {country_code} ({fips_code})")
            return True
        else:
            print(f"  ダウンロード失敗: {country_code} ({fips_code}) - HTTP {response.status_code}")
            return False
    except Exception as e:
        print(f"  エラー: {country_code} ({fips_code}) - {e}")
        return False

def main():
    # パスの設定
    script_dir = Path(__file__).parent
    countries_file = script_dir / "data" / "country" / "countries_list.json"
    output_dir = script_dir / "data" / "country" / "maps"
    
    # 出力ディレクトリを作成
    output_dir.mkdir(parents=True, exist_ok=True)
    
    # 国リストを読み込み
    with open(countries_file, "r", encoding="utf-8") as f:
        countries = json.load(f)
    
    print(f"国数: {len(countries)}")
    print(f"出力先: {output_dir}")
    print("-" * 50)
    
    success_count = 0
    fail_count = 0
    skip_count = 0
    
    for country in countries:
        country_code = country["country_code"]
        name = country["name_ja"]
        
        # FIPSコードを取得
        fips_code = ISO_TO_FIPS.get(country_code)
        
        if fips_code is None:
            print(f"  スキップ（マッピングなし）: {country_code} - {name}")
            skip_count += 1
            continue
        
        if download_map(country_code, fips_code, output_dir):
            success_count += 1
        else:
            fail_count += 1
        
        # サーバーに負荷をかけないよう少し待機
        time.sleep(0.5)
    
    print("-" * 50)
    print(f"完了: 成功 {success_count}, 失敗 {fail_count}, スキップ {skip_count}")

if __name__ == "__main__":
    main()
