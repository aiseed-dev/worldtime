#!/bin/sh

# Xcode Cloud用のビルド前セットアップスクリプト（詳細版）
# ios/ci_scripts/ci_post_clone.sh

set -e  # エラーが発生したら即座に終了

echo "======================================"
echo "🚀 Flutter Setup for Xcode Cloud"
echo "======================================"

# 環境変数の設定
export FLUTTER_ROOT="$HOME/flutter"
export PATH="$FLUTTER_ROOT/bin:$PATH"

# 使用するFlutterのバージョン（必要に応じて変更）
FLUTTER_VERSION="stable"  # または "3.24.0" などの特定バージョン

echo "📍 Working directory: $CI_WORKSPACE"
echo "📍 Flutter root: $FLUTTER_ROOT"

# 1. Flutterのクローンまたは更新
if [ ! -d "$FLUTTER_ROOT" ]; then
    echo ""
    echo "📦 Cloning Flutter SDK (branch: $FLUTTER_VERSION)..."
    git clone https://github.com/flutter/flutter.git "$FLUTTER_ROOT" \
        --depth 1 \
        --branch "$FLUTTER_VERSION"
    echo "✅ Flutter SDK cloned successfully"
else
    echo ""
    echo "✅ Flutter SDK already exists"
    echo "🔄 Updating Flutter SDK..."
    cd "$FLUTTER_ROOT"
    git fetch
    git checkout "$FLUTTER_VERSION"
    git pull
fi

# 2. Flutterの初期化
echo ""
echo "🔧 Initializing Flutter..."
flutter config --no-analytics
flutter precache --ios

# 3. Flutterのバージョン確認
echo ""
echo "📱 Flutter version info:"
flutter --version
echo ""

# 4. Flutter doctorの実行
echo "🔍 Running Flutter doctor..."
flutter doctor -v
echo ""

# 5. プロジェクトディレクトリに移動
cd "$CI_WORKSPACE"
echo "📂 Current directory: $(pwd)"

# 6. Flutter clean（念のため）
echo ""
echo "🧹 Cleaning Flutter project..."
flutter clean

# 7. 依存関係の取得
echo ""
echo "📦 Getting Flutter dependencies..."
flutter pub get

# 8. Flutterのビルドファイル生成
echo ""
echo "🏗️ Generating build files..."
flutter pub run build_runner build --delete-conflicting-outputs 2>/dev/null || echo "No build_runner configured (this is OK)"

# 9. CocoaPodsのインストール確認
echo ""
echo "🍎 Checking CocoaPods..."
if ! command -v pod &> /dev/null; then
    echo "⚠️ CocoaPods not found, installing..."
    sudo gem install cocoapods
else
    echo "✅ CocoaPods is installed: $(pod --version)"
fi

# 10. CocoaPodsの依存関係を更新
echo ""
echo "📦 Installing CocoaPods dependencies..."
# 重要: リポジトリのルートから ios ディレクトリに移動
cd "/Volumes/workspace/repository/ios"
echo "📂 CocoaPods directory: $(pwd)"
pod install --repo-update
echo "✅ CocoaPods dependencies installed"

# 11. 完了
echo ""
echo "======================================"
echo "✅ Setup completed successfully!"
echo "======================================"
echo ""
echo "📊 Summary:"
echo "  - Flutter: $(flutter --version | head -n 1)"
echo "  - CocoaPods: $(pod --version)"
echo "  - Workspace: $CI_WORKSPACE"
echo ""