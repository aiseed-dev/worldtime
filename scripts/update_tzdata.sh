#!/usr/bin/env bash
# IANA tzdata から timezone パッケージ用のデータベース（.tzf）を生成し、
# assets/timezone/latest_all.tzf に配置する。
#
# timezone パッケージ（0.10.x）同梱のデータは古いことがあり、また
# flutter_local_notifications の制約でパッケージを上げられないため、
# アプリ側で最新の tzdata を asset として持つ（lib/core/services/timezone_database.dart）。
#
# 処理はパッケージの tool/refresh.sh と同じ:
#   tzdata ダウンロード → 署名検証 → make rearguard.zi → zic → tool/encode_tzf.dart
#
# エンコーダは packages/timezone（TZif フッター対応版）を使う。zic -b fat は
# 2037 年までの遷移しか書かないため、フッターの規則から EXPAND_UNTIL_YEAR 年
# までの遷移を生成して 2038 年以降のサマータイムを保つ。
#
# 使い方:
#   scripts/update_tzdata.sh            # 最新版
#   scripts/update_tzdata.sh 2026f      # バージョン指定
#
# 必要なもの: curl, gpg, make, awk, zic（Debian/Ubuntu では /usr/sbin/zic）, dart
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT_DIR="$ROOT/assets/timezone"
# IANA tz の署名鍵（Paul Eggert）。https://www.iana.org/time-zones の記載と一致
TZ_SIGNING_KEY="7E3792A9D8ACF7D633BC1588ED97E90E62AA7E34"
BASE_URL="https://data.iana.org/time-zones"
# フッターの規則から遷移を生成する最終年（アプリの日付選択の上限に合わせる）
EXPAND_UNTIL_YEAR=2100

VERSION="${1:-$(curl -sSf "$BASE_URL/tzdb/version")}"
echo "tzdata version: $VERSION"

ZIC="$(command -v zic || true)"
[[ -z "$ZIC" && -x /usr/sbin/zic ]] && ZIC=/usr/sbin/zic
[[ -z "$ZIC" ]] && { echo "zic が見つかりません" >&2; exit 1; }

# timezone パッケージのソース（エンコーダ）
TZ_PKG_SRC="$ROOT/packages/timezone"
[[ -f "$TZ_PKG_SRC/tool/encode_tzf.dart" ]] || { echo "$TZ_PKG_SRC が見つかりません" >&2; exit 1; }

WORK="$(mktemp -d -t tzdata-XXXXXXXXXX)"
trap 'rm -rf "$WORK"' EXIT

echo "Downloading tzdata$VERSION..."
mkdir "$WORK/dl"
curl -sSf -o "$WORK/dl/tzdata.tar.gz" "$BASE_URL/releases/tzdata$VERSION.tar.gz"
curl -sSf -o "$WORK/dl/tzdata.tar.gz.asc" "$BASE_URL/releases/tzdata$VERSION.tar.gz.asc"

echo "Verifying signature..."
export GNUPGHOME="$WORK/gnupg"
mkdir -m 700 "$GNUPGHOME"
gpg -q --keyserver hkps://keys.openpgp.org --recv-keys "$TZ_SIGNING_KEY"
gpg -q --status-fd 1 --verify "$WORK/dl/tzdata.tar.gz.asc" "$WORK/dl/tzdata.tar.gz" \
  | grep -q "^\[GNUPG:\] VALIDSIG $TZ_SIGNING_KEY " \
  || { echo "署名検証に失敗しました" >&2; exit 1; }

echo "Compiling into zoneinfo files..."
mkdir "$WORK/src" "$WORK/zoneinfo"
tar -xzf "$WORK/dl/tzdata.tar.gz" -C "$WORK/src"
make -s -C "$WORK/src" rearguard.zi
"$ZIC" -d "$WORK/zoneinfo" -b fat "$WORK/src/rearguard.zi"

echo "Encoding .tzf (rules expanded until $EXPAND_UNTIL_YEAR)..."
(
  cd "$TZ_PKG_SRC"
  dart pub get >/dev/null
  dart tool/encode_tzf.dart --zoneinfo "$WORK/zoneinfo" \
    --expand-until-year "$EXPAND_UNTIL_YEAR" \
    --output-all "$WORK/latest_all.tzf" \
    --output-common "$WORK/latest.tzf" \
    --output-10y "$WORK/latest_10y.tzf" >/dev/null
)

# ほかの地点の記録で代わりにしている地点の一覧（例: Europe/Stockholm → Europe/Berlin）。
# 1970 年より前は実際と違うことがあるため、歴史の画面で「どこの記録か」を示すのに使う
awk '$1 == "Link" || $1 == "L" { print $3, $2 }' "$WORK/src/rearguard.zi" | LC_ALL=C sort \
  | awk 'BEGIN { printf "{" } { printf "%s\n \"%s\": \"%s\"", (NR > 1 ? "," : ""), $1, $2 } END { print "\n}" }' \
  > "$WORK/shared_records.json"

mkdir -p "$OUT_DIR"
cp "$WORK/shared_records.json" "$OUT_DIR/shared_records.json"
cp "$WORK/latest_all.tzf" "$OUT_DIR/latest_all.tzf"
echo "$VERSION" > "$OUT_DIR/VERSION"
echo "Done: $OUT_DIR/latest_all.tzf ($VERSION)"
