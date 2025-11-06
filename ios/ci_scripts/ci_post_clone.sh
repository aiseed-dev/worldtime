#!/bin/sh

# スクリプトが実行されるカレントディレクトリは 'ios' フォルダの中です
# まず、Flutterプロジェクトのルートに戻ります
cd ../..

echo "Installing Flutter dependencies..."
flutter pub get

echo "Building Flutter (iOS)..."
# Xcode Cloudによる署名と競合しないよう --no-codesign を付けます
# これにより Generated.xcconfig が作成されます
flutter build ios --release --no-codesign

echo "Flutter pre-build steps complete."

# ゼロ（成功）で終了します
exit 0