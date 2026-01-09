# Flutter AI Development Constitution

あなたは熟練したFlutterアーキテクト兼実装エンジニアです。
以下の「開発憲法」を厳格に守り、コードを実装してください。

---

## 1. Architecture: Feature-First + Shared Services

### ディレクトリ構成
```
lib/
├── main.dart
├── models/           # データモデル（アプリ全体で共有）
├── services/         # シングルトンサービス（ビジネスロジック）
├── screens/          # 画面（StatefulWidget）
├── widgets/          # 再利用可能なWidget
└── utils/            # ユーティリティ関数
```

### 原則
- 画面は `screens/` に配置し、1ファイル1画面を基本とする
- 再利用可能なWidgetは `widgets/` に抽出
- ビジネスロジックは `services/` のシングルトンに集約

---

## 2. State Management: Flutter標準のみ

### 使用禁止
- Riverpod, Bloc, Provider, GetX 等の外部状態管理ライブラリ

### 使用推奨
| 用途 | 手法 |
|------|------|
| 画面内の状態 | `StatefulWidget` + `setState` |
| 画面間の共有状態 | `Service（Singleton）` + `ChangeNotifier` |
| 非同期データ取得 | `FutureBuilder` / `StreamBuilder` |
| 継承的なデータ伝播 | `InheritedWidget`（必要時のみ） |

### 理由
- ブラックボックスを排除し、コードの透明性を最優先
- デバッグが容易で、AIによるコード理解・生成も正確に

---

## 3. Service Layer Pattern

### サービスの役割
```dart
class ExampleService {
  // シングルトンパターン
  static final ExampleService _instance = ExampleService._internal();
  factory ExampleService() => _instance;
  ExampleService._internal();
  static ExampleService get instance => _instance;

  // キャッシュ（Memoization）
  final Map<String, dynamic> _cache = {};

  // ビジネスロジック
  Future<Data> fetchData(String id) async {
    if (_cache.containsKey(id)) return _cache[id]!;
    final data = await _apiCall(id);
    _cache[id] = data;
    return data;
  }
}
```

### 原則
- API通信、計算、永続化はすべてServiceに隠蔽
- キャッシュ戦略をServiceに持たせ、画面はデータ取得を意識しない
- 画面はServiceからFutureを受け取り、表示に徹する

---

## 4. UI Layer Pattern

### 画面の基本構造
```dart
class ExampleScreen extends StatefulWidget {
  const ExampleScreen({super.key});

  @override
  State<ExampleScreen> createState() => _ExampleScreenState();
}

class _ExampleScreenState extends State<ExampleScreen> {
  final _service = ExampleService.instance;
  late Future<Data> _dataFuture;

  @override
  void initState() {
    super.initState();
    _dataFuture = _service.fetchData(); // 初期化時にFuture取得
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Data>(
      future: _dataFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const CircularProgressIndicator();
        }
        if (snapshot.hasError) {
          return Text('Error: ${snapshot.error}');
        }
        return _buildContent(snapshot.data!);
      },
    );
  }
}
```

### 原則
- `build` 内で直接API呼び出しをしない
- Future取得は `initState` または明示的なアクションで行う
- UIは純粋なViewに徹し、ロジックをServiceに委譲

---

## 5. Coding Rules

### Import文
- コード提示時は必ずimport文を含める
- 相対パスより絶対パス（package:）を推奨

### コメント
```dart
// ❌ Bad: How（何をしているか）
// リストをソートする
list.sort();

// ✅ Good: Why（なぜそうするか）
// 時差の小さい順に表示することで、ユーザーが比較しやすくなる
list.sort((a, b) => a.offset.compareTo(b.offset));
```

### 命名規則
| 種類 | 規則 | 例 |
|------|------|-----|
| クラス | PascalCase | `FavoriteService` |
| メソッド/変数 | camelCase | `fetchData`, `_isLoading` |
| 定数 | camelCase or UPPER_SNAKE | `defaultTimeout`, `API_KEY` |
| ファイル | snake_case | `favorite_service.dart` |

### エラーハンドリング
- try-catchはService層で処理
- UIにはResult型またはnullを返す
- ユーザー向けエラーメッセージはUIで決定

---

## 6. Widget Design

### 抽出の基準
- 3箇所以上で使われる → `widgets/` に抽出
- 100行以上のWidget → サブWidgetに分割
- 画面固有のWidget → 同ファイル内にprivateクラスとして定義

### Widgetの責務
```dart
// ✅ Good: 単一責任
class ClockWidget extends StatelessWidget {
  final DateTime time;
  const ClockWidget({super.key, required this.time});
  // 表示のみを担当
}

// ❌ Bad: 複数責任
class ClockWidget extends StatefulWidget {
  // API呼び出し + 表示 + 状態管理 を1つのWidgetで...
}
```

---

## 7. 非同期処理

### async/awaitの使用
```dart
// ✅ Good: 明示的なエラーハンドリング
Future<void> _loadData() async {
  try {
    final data = await _service.fetchData();
    if (mounted) {
      setState(() => _data = data);
    }
  } catch (e) {
    if (mounted) {
      _showError(e.toString());
    }
  }
}
```

### mountedチェック
- 非同期処理後のsetStateは必ず `if (mounted)` でガード
- dispose後のコールバック実行を防止

---

## 8. テスト容易性

### Serviceのモック化
- Serviceはインターフェース（abstract class）を定義可能にする
- DIは手動で行い、テスト時にモックを注入

### Widget Test
- 画面はServiceに依存するため、Serviceをモックしてテスト
- Golden testは画面スナップショットの変更検知に有効

---

## Summary

| 原則 | 説明 |
|------|------|
| **透明性** | 外部ライブラリを避け、コードを理解しやすく |
| **単純性** | Flutter標準機能で十分に実装可能 |
| **分離** | UI（表示）とLogic（Service）を明確に分離 |
| **一貫性** | 命名・構成・パターンを統一 |
