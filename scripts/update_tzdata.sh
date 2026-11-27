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

VERSION="${1:-$(curl -sSf "$BASE_URL/tzdb/version")}"
echo "tzdata version: $VERSION"

ZIC="$(command -v zic || true)"
[[ -z "$ZIC" && -x /usr/sbin/zic ]] && ZIC=/usr/sbin/zic
[[ -z "$ZIC" ]] && { echo "zic が見つかりません" >&2; exit 1; }

# timezone パッケージのソース（エンコーダ）を pub cache から取得
TZ_PKG_VERSION="$(awk '/^  timezone:/{f=1} f && /version:/{gsub(/"/,"",$2); print $2; exit}' "$ROOT/pubspec.lock")"
TZ_PKG_SRC="${PUB_CACHE:-$HOME/.pub-cache}/hosted/pub.dev/timezone-$TZ_PKG_VERSION"
[[ -d "$TZ_PKG_SRC" ]] || { echo "timezone-$TZ_PKG_VERSION が pub cache にありません（flutter pub get を実行）" >&2; exit 1; }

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

echo "Encoding .tzf with timezone-$TZ_PKG_VERSION..."
cp -r "$TZ_PKG_SRC" "$WORK/pkg"
chmod -R u+w "$WORK/pkg"
(
  cd "$WORK/pkg"
  dart pub get >/dev/null
  dart tool/encode_tzf.dart --zoneinfo "$WORK/zoneinfo" \
    --output-all "$WORK/latest_all.tzf" \
    --output-common "$WORK/latest.tzf" \
    --output-10y "$WORK/latest_10y.tzf" >/dev/null
)

mkdir -p "$OUT_DIR"
cp "$WORK/latest_all.tzf" "$OUT_DIR/latest_all.tzf"
echo "$VERSION" > "$OUT_DIR/VERSION"
echo "Done: $OUT_DIR/latest_all.tzf ($VERSION)"
