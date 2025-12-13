# テキストスケーリング対応ガイドライン

## 概要

iPhoneやAndroidのテキストサイズ設定（アクセシビリティ設定）に対する対応方針をまとめたドキュメントです。

## 基本方針

### 1. **時計表示 → スケーリング無効**
- デジタル時計の数字
- アナログ時計のサイズ
- 時刻に関連する固定サイズの要素

**理由**: デザインの一部として固定サイズが必要。Google Clock、Apple Clockも同様。

**実装方法**:
```dart
TextScaleUtils.noScaling(
  child: Text('12:34', style: TextStyle(fontSize: 48)),
)
```

### 2. **UI要素 → スケーリング制限**
- ボタンのラベル
- リストアイテムのテキスト
- タブバーのラベル
- ダイアログのテキスト

**理由**: アクセシビリティを尊重しつつ、レイアウト崩れを防ぐ。

**実装方法**:
```dart
TextScaleUtils.clampedScaling(
  maxScaleFactor: 1.3, // 最大130%まで
  child: Text('設定'),
)
```

### 3. **設定画面・ヘルプ → スケーリング許可**
- 設定画面の説明文
- ヘルプテキスト
- 長文の説明

**理由**: 読みやすさが最優先。レイアウトはスクロールで対応。

**実装方法**:
```dart
// 通常通り、特別な対応不要
Text('設定の説明文...')
```

## 対応が必要なファイル

### 優先度：高（Apple審査に影響）

#### ✅ 完了
- [x] `lib/widgets/digital_clock_widget.dart` - デジタル時計
- [x] `lib/widgets/timezone_header_widget.dart` - タイムゾーンヘッダー
  - 日付表示、UTCオフセット、場所名を固定サイズに設定
- [x] `lib/widgets/time_difference_widget.dart` - 時差表示
- [x] `lib/widgets/timezone_info_widget.dart` - タイムゾーン情報
- [x] `lib/widgets/favorite_clock_list_widget.dart` - お気に入り時計リスト
  - 都市名にスケーリング制限（最大1.3倍）を適用
- [x] `lib/screens/world_clock_screen.dart` - ワールドクロック画面
  - タイトルにスケーリング制限（最大1.2倍）を適用

### 優先度：中（ユーザー体験向上）

- [ ] `lib/screens/location_search_screen.dart` - 場所検索
  - セクションインデックス（L611, L743）
  
- [ ] `lib/screens/country_list_screen.dart` - 国リスト
  - セクションインデックス（L564, L696）

### 優先度：低（現状問題なし）

- 設定画面
- About画面
- エラーメッセージ

## 実装チェックリスト

### 時計表示の修正手順

1. **インポート追加**
```dart
import '../utils/text_scale_utils.dart';
```

2. **時計表示をラップ**
```dart
// 修正前
Text('12:34', style: TextStyle(fontSize: 48))

// 修正後
TextScaleUtils.noScaling(
  child: Text('12:34', style: TextStyle(fontSize: 48)),
)
```

3. **動作確認**
- iPhoneの設定 → アクセシビリティ → 画面表示とテキストサイズ → さらに大きな文字
- Androidの設定 → ユーザー補助 → フォントサイズ

## Apple審査のポイント

### ✅ 審査を通過するために必須
1. オーバーフローエラーがない
2. すべてのテキストが読める
3. ボタンがタップできる

### ⭐ 審査官に良い印象を与える
1. 時計表示が美しく一貫している
2. アクセシビリティ設定でクラッシュしない
3. 適切にスケーリングを制御している

### ❌ やらなくていいこと
1. すべてのテキストを完全にスケーリング対応
2. ピクセルパーフェクトな調整
3. 過度なカスタマイズ

## テスト方法

### iOS
1. 設定 → アクセシビリティ → 画面表示とテキストサイズ
2. 「さらに大きな文字」をオン
3. スライダーを最大に設定
4. アプリを起動して確認

### Android
1. 設定 → ユーザー補助 → フォントサイズ
2. 最大に設定
3. アプリを起動して確認

## 参考

- Google Clock: 時計表示は固定サイズ、設定画面はスケーリング対応
- Apple Clock: 同様のアプローチ
- Material Design: アクセシビリティガイドライン

## 更新履歴

- 2025-12-13: 初版作成
- 2025-12-13: `digital_clock_widget.dart` 対応完了
