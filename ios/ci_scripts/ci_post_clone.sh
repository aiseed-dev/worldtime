#!/bin/sh

# Xcode Cloud用のビルド前セットアップスクリプト
# このスクリプトは、リポジトリのクローン後、ビルド前に自動実行されます

set -e  # エラーが発生したら即座に終了

echo "🚀 Starting Flutter setup for Xcode Cloud..."

# Flutterのインストールディレクトリ
export FLUTTER_ROOT="$HOME/flutter"
export PATH="$FLUTTER_ROOT/bin:$PATH"

# 1. Flutterのクローン（まだない場合）
if [ ! -d "$FLUTTER_ROOT" ]; then
    echo "📦 Cloning Flutter SDK..."
    git clone https://github.com/flutter/flutter.git "$FLUTTER_ROOT" --depth 1 --branch stable
else
    echo "✅ Flutter SDK already exists"
fi

# 2. Flutterのバージョン確認
echo "📱 Flutter version:"
flutter --version

# 3. Flutter doctorの実行（問題チェック）
echo "🔍 Running Flutter doctor..."
flutter doctor

# 4. 依存関係の取得
echo "📦 Getting Flutter dependencies..."
cd "$CI_WORKSPACE"
flutter pub get

# 5. CocoaPodsの依存関係を更新
echo "🍎 Installing CocoaPods dependencies..."
cd ios
pod install

echo "✅ Flutter setup completed successfully!"