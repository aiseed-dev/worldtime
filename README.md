# worldtime

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Android
公開用ビルド

```bash
`flutter build appbundle --release`
```

## iOS開発のワークフロー

### **パターン1: シミュレータで確認**

```bash
# 1. シミュレータ起動
open -a Simulator

# 2. アプリ実行
flutter run
```

**それだけ！**

---

### **パターン2: 実機で確認**

```bash
# 1. iPhoneをMacにUSB接続

# 2. デバイスを選択して実行
flutter run

# Flutterが自動的にiPhoneを検出
# 初回のみ：iPhone側で「信頼」をタップ
```

**それだけ！**

---

### **パターン3: App Store Connect にアップロード**

```bash
# 1. バージョン番号を増やす
# pubspec.yaml
version: 1.0.0+2  # Build番号を +1

# 2. Xcodeを開く
open ios/Runner.xcworkspace

# 3. スキームを変更
# 上部：Runner → Any iOS Device (arm64)

# 4. Archive作成
# メニュー：Product → Archive

# 5. アップロード
# Organizer（自動で開く）→ Distribute App → Upload
```

**以上！**

---

## チートシート（保存推奨）

```bash
# ========================================
# iOS開発クイックリファレンス
# ========================================

# --- シミュレータ ---
flutter run

# --- 実機 ---
# iPhoneをUSB接続してから
flutter run

# --- Archive & Upload ---
# 1. version: 1.0.0+X  # Xを増やす
# 2. open ios/Runner.xcworkspace
# 3. Any iOS Device (arm64)
# 4. Product → Archive
# 5. Distribute App → Upload

# --- トラブル時 ---
flutter clean
cd ios && pod install && cd ..
open ios/Runner.xcworkspace
```

---

## よくあるトラブルと解決法

### **問題1: 実機が認識されない**

```bash
# iPhone側：
# 設定 → 一般 → VPN とデバイス管理 → 開発元を信頼

# Mac側：
flutter doctor
```

### **問題2: Archiveできない**

```bash
# クリーンして再試行
flutter clean
cd ios
rm -rf Pods
rm Podfile.lock
pod install
cd ..
open ios/Runner.xcworkspace
```

### **問題3: Build番号エラー**

```yaml
# pubspec.yaml
# Build番号は必ず前回より大きく
version: 1.0.0+3  # 前回が+2なら+3に
```

---

## 覚えるべき3つのコマンド

```bash
# 1. 開発中
flutter run

# 2. トラブル時
flutter clean

# 3. Archive時
open ios/Runner.xcworkspace
```

**この3つだけ！**

---

## フローチャート

```
開発中
  ↓
flutter run
  ↓
OK？ → No → 修正 → flutter run
  ↓
 Yes
  ↓
pubspec.yaml でバージョン+1
  ↓
open ios/Runner.xcworkspace
  ↓
Product → Archive
  ↓
Distribute App → Upload
  ↓
完了！
```

---

## メモ用紙（印刷推奨）

```
┌─────────────────────────────────┐
│  iOS開発メモ                     │
├─────────────────────────────────┤
│                                 │
│  □ シミュレータ                  │
│    flutter run                  │
│                                 │
│  □ 実機                         │
│    iPhoneをUSB接続              │
│    flutter run                  │
│                                 │
│  □ アップロード                  │
│    1. version: 1.0.0+__        │
│    2. open ios/Runner.xcworkspace │
│    3. Any iOS Device (arm64)   │
│    4. Product → Archive        │
│    5. Distribute App → Upload  │
│                                 │
│  □ トラブル時                   │
│    flutter clean               │
│    cd ios && pod install       │
│                                 │
└─────────────────────────────────┘
```

---

## 最小限の手順（究極に簡潔）

### **日常開発**
```bash
flutter run
```

### **アップロード**
```bash
# pubspec.yaml: version: 1.0.0+X を増やす
open ios/Runner.xcworkspace
# Product → Archive → Upload
```

**以上！**

---


