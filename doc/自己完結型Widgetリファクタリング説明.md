# 自己完結型Widgetリファクタリング説明

## 🎯 変更の目的

Riverpodなどの状態管理ツールを使わず、各Widgetが独立してデータ取得・状態管理・更新を行う設計に変更しました。これにより以下のメリットがあります：

- サマータイムの開始/終了に各ClockItemWidgetが独立して対応
- お気に入りリストの変更を効率的に検知
- コードの責任範囲が明確になり、保守性が向上
- Widgetの再利用性が向上
- Webサーバー版への拡張も視野に入れた設計

## 📁 ファイル構成

### 1. **world_clock_screen.dart** (画面)
- **役割**: Widgetの配置のみを担当
- **変更点**:
    - データ取得ロジックを削除
    - 画面遷移から戻ってきた時の処理を削除（不要）
    - StatelessWidgetに変更
    - `FavoriteClockListWidget`を配置するだけのシンプルな構造

### 2. **favorite_clock_list_widget.dart** (リストWidget)
- **役割**: お気に入りリスト全体のデータ取得と変更検知
- **機能**:
    - お気に入りデータの読み込み
    - 画面に戻ってきた時にお気に入りリストの変更をチェック
    - 変更があった場合のみ再読み込み
    - エラーハンドリング
    - ローディング表示
- **自己完結性**:
    - 独自のStateを持つ
    - 独自にお気に入りIDリストを保持
    - RouteAwareで画面復帰を検知
    - **Timerは不要** - サマータイム対応は各時計Widgetが担当

### 3. **clock_item_widget.dart** (個別時計Widget)
- **役割**: 個々の時計アイテムの表示と更新
- **機能**:
    - 1秒ごとの時刻更新（アナログ時計の秒針対応）
    - 時差計算（サマータイム対応含む）
    - 昼夜判定による背景色変更
    - サマータイム表示
- **自己完結性**:
    - 独自のStateを持つ
    - 独自のTimerで1秒ごとに更新
    - **サマータイム対応もここで完結**
    - 計算ロジックはTimeDiffServiceに委譲

### 4. **time_diff_service.dart** (計算サービス)
- **役割**: 時差計算の純粋なロジック
- **特徴**:
    - 静的メソッドのみ（インスタンス化不要）
    - 再利用可能な計算関数群
    - テストしやすい設計

### 5. **weather_widget.dart** (JSON取得の例)
- **役割**: 外部JSONデータを取得する自己完結型Widgetのテンプレート
- **機能**:
    - HTTP通信でJSON取得
    - 定期的な自動更新
    - エラーハンドリング
    - 再試行機能
- **使用例**: 気象データ、ニュース、為替レートなど

## 🔄 データフロー

### 従来の設計
```
WorldClockScreen
  ├─ FutureBuilder
  ├─ データ取得ロジック
  ├─ Timer (1分更新)
  ├─ 画面遷移後の強制リロード
  └─ ClockListItem (StatelessWidget)
```

### 新しい設計
```
WorldClockScreen (StatelessWidget)
  └─ FavoriteClockListWidget (StatefulWidget)
      ├─ 独自のデータ取得
      ├─ お気に入りIDリストを保持
      ├─ RouteAwareで変更検知（効率的）
      └─ ClockItemWidget (StatefulWidget) × N個
          ├─ Timer (1秒): 時刻表示更新
          ├─ Timer (15分): TimezoneInfoチェック
          │   └─ TimezoneInfoCache.get()
          │       ├─ end未到達 → キャッシュ返却
          │       └─ end到達 → 新規作成
          └─ TimeDiffService (計算)
```

## ⚡ 更新の仕組み

### リストの更新 (FavoriteClockListWidget)
- **タイミング**: 画面に戻ってきた時のみ
- **方法**:
    1. FavoriteServiceのリストと独自保持のIDリストを比較
    2. 変更があった場合のみ再読み込み
    3. 変更がなければ何もしない（効率的）
- **Timerは不要**: サマータイム対応は各時計Widget側で完結

### 個別時計の更新 (ClockItemWidget)
- **時刻更新**: 1秒ごと（アナログ時計の秒針用）
- **TimezoneInfo更新**: 15分ごと
    - TimezoneInfoCache.get()を呼び出し
    - キャッシュの`end`を過ぎている場合のみ新しいTimezoneInfoが作成される
    - オフセットやDST状態が変わった場合のみsetState()
- **効率化**:
    - 1秒ごとの更新では、保持している`_currentTimezone.offset`を使用
    - TimezoneInfoのチェックは15分に1回で十分
    - サマータイムの切り替わりにも15分以内に対応

### TimezoneInfoCacheの設計（参考）
```dart
// Webサーバーでも効率的に動作する設計
static TimezoneInfo get(String timezoneName) {
  final now = DateTime.now().millisecondsSinceEpoch;
  
  // キャッシュにない、またはendを過ぎている場合は新規作成
  if (!_cache.containsKey(timezoneName) ||
      _cache[timezoneName]!.end <= now) {
    _cache[timezoneName] = TimezoneInfo.fromName(timezoneName);
  }
  
  return _cache[timezoneName]!;
}
```

**メリット**:
- Flutterアプリ: 15分ごとのチェックで処理負荷削減
- キャッシュの有効期限（end）で自動管理

### Webサーバー版への拡張（将来）

Webサーバー版では、さらに効率化するため`next offset`データも含める設計が可能です：

```dart
class TimezoneInfo {
  final int offset;       // 現在のUTCオフセット
  final bool isDst;       // 現在DST中か
  final int end;          // 現在のタイムゾーン期間の終了時刻
  final int? nextOffset;  // 次のオフセット（サマータイム切り替わり後）
  final bool? nextIsDst;  // 次のDST状態
  // ...
}
```

**Webサーバー版のメリット**:
- クライアント側で`end`と`nextOffset`を見れば、次の切り替わりまでサーバーアクセス不要
- サーバーへのアクセスをほぼゼロに削減
- 多数のユーザーがいてもサーバー負荷が低い
- Flutter Webとしての公開も検討可能

## 🎨 設計のポイント

### 1. **効率的な更新戦略**
- **リスト側**: 変更検知のみ（Timerなし）
- **時計側**:
    - 時刻表示: 1秒ごと
    - TimezoneInfo: 15分ごと
- 無駄な処理を最小限に抑制

### 2. **TimezoneInfoの効率的な管理**
```dart
// ClockItemWidget内
// 15分ごとにチェック
_timezoneCheckTimer = Timer.periodic(const Duration(minutes: 15), (timer) {
  final newTimezone = TimezoneInfoCache.get(widget.location.timezone);
  
  // 変更があった場合のみ更新
  if (_currentTimezone.offset != newTimezone.offset ||
      _currentTimezone.isDst != newTimezone.isDst) {
    setState(() {
      _currentTimezone = newTimezone;
    });
  }
});
```

**ポイント**:
- TimezoneInfoCacheは`end`フィールドで有効期限を管理
- 有効期限内は同じオブジェクトを返す（キャッシュ効率）
- 15分ごとのチェックで、サマータイムの切り替わりにも対応
- Webサーバーでも同じ設計が使える

### 3. **サマータイム対応の完全委譲**
- ClockItemWidgetが15分ごとにTimezoneInfoを更新
- サマータイムの開始/終了時も自動で切り替わる
- 親Widgetのリスト再構築は不要

### 4. **お気に入りリストの変更検知**
```dart
// FavoriteClockListWidget内
void didPopNext() {
  // 画面に戻ってきた時
  final currentIds = FavoriteService.instance.favorites;
  if (!_listEquals(_currentFavoriteIds, currentIds)) {
    _loadFavorites(); // 変更があった場合のみ
  }
}
```

### 5. **FavoriteServiceのシングルトン化**
```dart
// 既にシングルトンとして実装されている想定
FavoriteService.instance.favorites
```

## 💡 利点

### 1. **パフォーマンスの最適化**
- 不要な再構築を削減
- 変更があった場合のみデータ取得
- TimezoneInfoは15分ごとのチェック（Webサーバーでも効率的）
- キャッシュの有効期限（end）で自動管理
- メモリ効率の向上

### 2. **コードの明確性**
- 各ファイルの責任が明確
- 画面はWidgetの配置のみ
- ビジネスロジックはServiceに分離

### 3. **保守性の向上**
- 変更の影響範囲が限定的
- デバッグが容易
- テストしやすい

### 4. **サマータイム対応**
- 各ClockItemWidgetが15分ごとに独立してチェック
- 切り替わりから15分以内に自動対応
- リスト側での定期更新が不要
- タイムゾーン変更時も柔軟に対応

### 5. **拡張性**
- 新機能は新しいWidgetを追加するだけ
- 既存コードへの影響なし
- Webサーバーでも同じ設計が使える

### パターン1: 内部計算型
**使用例**: 時差計算、日付計算など

```dart
class SelfContainedWidget extends StatefulWidget {
  @override
  State createState() => _SelfContainedWidgetState();
}

class _SelfContainedWidgetState extends State {
  Timer? _timer;
  
  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(Duration(...), (_) {
      setState(() {}); // 定期更新
    });
  }
  
  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
  
  // 計算ロジックはServiceクラスに委譲
  Widget build(BuildContext context) {
    final result = MyService.calculate(...);
    return Text(result);
  }
}
```

### パターン2: 外部JSON取得型
**使用例**: 気象データ、ニュース、API連携など

```dart
class JsonFetchWidget extends StatefulWidget {
  final String dataId;
  final Duration updateInterval;
  
  const JsonFetchWidget({
    required this.dataId,
    this.updateInterval = const Duration(minutes: 30),
  });
  
  @override
  State createState() => _JsonFetchWidgetState();
}

class _JsonFetchWidgetState extends State {
  Timer? _timer;
  Map<String, dynamic>? _data;
  bool _isLoading = true;
  String? _error;
  
  @override
  void initState() {
    super.initState();
    _fetchData();
    _timer = Timer.periodic(updateInterval, (_) {
      _fetchData();
    });
  }
  
  Future<void> _fetchData() async {
    try {
      final response = await http.get(...);
      setState(() {
        _data = json.decode(response.body);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }
  
  @override
  Widget build(BuildContext context) {
    if (_isLoading) return CircularProgressIndicator();
    if (_error != null) return ErrorWidget();
    return DataDisplay(data: _data);
  }
}
```

## 🎨 利点

### 1. **コードの明確性**
- 各ファイルの責任が明確
- 画面はWidgetの配置のみ
- ビジネスロジックはServiceに分離

### 2. **保守性の向上**
- 変更の影響範囲が限定的
- デバッグが容易
- テストしやすい

### 3. **再利用性**
- Widgetを他の画面でも使える
- Serviceの計算ロジックを他の機能でも使える

### 4. **サマータイム対応**
- 各Widgetが独立して更新
- 親Widgetの再構築で子Widgetも更新される
- タイムゾーン変更時も柔軟に対応

### 5. **パフォーマンス**
- 必要な部分だけ更新
- リスト全体の再構築とアイテムの秒単位更新を分離

## 🔧 拡張方法

### 気象データの追加
```dart
// 画面に追加
WeatherWidget(
  cityId: locationId,
  updateInterval: Duration(minutes: 30),
)
```

### 時計タイプの切り替え
```dart
// ClockItemWidget内で設定から取得
final clockType = SettingsService.getClockType();
```

### 新しい情報の追加
新しい自己完結型Widgetを作成し、画面に配置するだけ：
```dart
Column(
  children: [
    FavoriteClockListWidget(),
    WeatherWidget(...),
    NewsWidget(...),
    ExchangeRateWidget(...),
  ],
)
```

## 📝 まとめ

この設計により、Riverpodなどの状態管理ツールを使わずに、各Widgetが効率的に動作する世界時計アプリが実現できました。

### Flutterアプリ版（現在の実装）
1. **FavoriteClockListWidget**: 変更検知のみ（Timerなし）
2. **ClockItemWidget**:
    - 時刻表示: 1秒ごと
    - TimezoneInfo: 15分ごと
3. **効率的な更新**:
    - お気に入りリスト: 変更があった場合のみ再取得
    - TimezoneInfo: キャッシュの有効期限（end）で自動管理
4. **シンプルな構造**: 画面は配置のみ、ロジックはWidgetとServiceに分離

### Webサーバー版への拡張可能性
`TimezoneInfo`に`nextOffset`を追加することで、さらなる効率化が可能：
- クライアント側で次の切り替わりまでの情報を保持
- サーバーへのアクセスをほぼゼロに削減
- Flutter Webとしての公開も検討可能（現在は迷っている段階）

### 共通設計の利点
提示いただいた`TimezoneInfoCache`の設計は、FlutterアプリとWebサーバーの両方で使える優れた設計です：
- `end`フィールドで有効期限を管理
- 有効期限内はキャッシュを返す
- 15分ごとのチェックでアクセス集中を防ぐ
- 将来のWebサーバー版でも同じ考え方が適用可能

将来の機能追加（気象データ、ニュースなど）も容易な構造になっています。