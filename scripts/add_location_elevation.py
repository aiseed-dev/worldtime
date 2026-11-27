#!/usr/bin/env python3
"""assets/locations/**/*.json に標高（elevation, メートル）を付与する。

標高は Open-Meteo Elevation API（Copernicus GLO-90 DEM, 90m解像度）から取得する。
https://open-meteo.com/en/docs/elevation-api

日の出・日の入り計算（EphemerisUtils.calculateSunTimes）で地平線の俯角補正に使う。

使い方:
    python3 scripts/add_location_elevation.py           # elevation 未設定の地点のみ
    python3 scripts/add_location_elevation.py --force   # 全地点を再取得
"""

import argparse
import json
import sys
import time
import urllib.parse
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LOCATIONS_DIR = ROOT / "assets" / "locations"
API_URL = "https://api.open-meteo.com/v1/elevation"
BATCH_SIZE = 100  # APIの1リクエストあたり上限


def fetch_elevations(coords: list[tuple[float, float]]) -> list[float]:
    query = urllib.parse.urlencode(
        {
            "latitude": ",".join(f"{lat:.5f}" for lat, _ in coords),
            "longitude": ",".join(f"{lon:.5f}" for _, lon in coords),
        }
    )
    req = urllib.request.Request(
        f"{API_URL}?{query}", headers={"User-Agent": "worldtime-data-script"}
    )
    with urllib.request.urlopen(req, timeout=30) as res:
        data = json.load(res)
    elevations = data["elevation"]
    if len(elevations) != len(coords):
        raise RuntimeError(f"件数不一致: {len(elevations)} != {len(coords)}")
    return elevations


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--force", action="store_true", help="既存の値も上書き")
    args = parser.parse_args()

    files = sorted(
        p for p in LOCATIONS_DIR.rglob("*.json") if p.name != "search.json"
    )
    targets = []
    for path in files:
        data = json.loads(path.read_text(encoding="utf-8"))
        if "lat" not in data or "lon" not in data:
            continue
        if not args.force and data.get("elevation") is not None:
            continue
        targets.append((path, data))

    print(f"対象: {len(targets)} / {len(files)} 地点")

    for i in range(0, len(targets), BATCH_SIZE):
        batch = targets[i : i + BATCH_SIZE]
        coords = [(float(d["lat"]), float(d["lon"])) for _, d in batch]
        elevations = fetch_elevations(coords)
        for (path, data), elev in zip(batch, elevations):
            if elev is None:
                continue
            # 1m単位で十分（俯角補正への影響は1m未満で無視できる）
            data["elevation"] = round(elev)
            path.write_text(
                json.dumps(data, ensure_ascii=False, indent=2),
                encoding="utf-8",
            )
        print(f"  {i + len(batch)} / {len(targets)}")
        time.sleep(1)  # APIへの負荷を抑える

    return 0


if __name__ == "__main__":
    sys.exit(main())
