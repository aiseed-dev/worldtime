#!/bin/sh
set -e

echo "🚀 Flutter setup for Xcode Cloud"

export FLUTTER_ROOT="$HOME/flutter"
export PATH="$FLUTTER_ROOT/bin:$PATH"

if [ ! -d "$FLUTTER_ROOT" ]; then
    echo "📦 Cloning Flutter SDK..."
    git clone https://github.com/flutter/flutter.git "$FLUTTER_ROOT" --depth 1 --branch stable
fi

echo "📦 flutter pub get..."
cd /Volumes/workspace/repository
flutter pub get

echo "🍎 pod install..."
cd /Volumes/workspace/repository/ios
pod install

echo "✅ Setup completed!"