// lib/widgets/reminder_form_widget.dart
import 'dart:async';
import 'package:flutter/material.dart';
import '../models/reminder.dart';
import '../services/reminder_service.dart';
import '../services/favorite_service.dart';
import '../services/speech_service.dart';
import '../services/calendar_service.dart';
import 'time_converter_widget.dart';

class ReminderFormWidget extends StatefulWidget {
  final Reminder? reminder; // 編集時は既存のリマインダーを渡す

  const ReminderFormWidget({super.key, this.reminder});

  @override
  State<ReminderFormWidget> createState() => _ReminderFormWidgetState();
}

class _ReminderFormWidgetState extends State<ReminderFormWidget> {
  final ReminderService _reminderService = ReminderService.instance;
  final FavoriteService _favoriteService = FavoriteService.instance;
  final SpeechService _speechService = SpeechService.instance;

  late TextEditingController _nameController;
  late TextEditingController _memoController;
  late int _selectedMillisFromEpoch;

  List<String> _favoriteNames = [];
  List<String> _favoriteTimezones = [];
  bool _hasError = false;

  // 音声入力関連
  bool _isListeningName = false;
  bool _isListeningMemo = false;
  StreamSubscription<String>? _statusSubscription;

  late bool _notifyOnEvent;
  late int? _notifyBeforeMillis;

  // カレンダー連携
  final CalendarService _calendarService = CalendarService.instance;
  bool _addToCalendar = false;
  bool _isCalendarLoading = false;

  // カレンダーUIテキスト（選択されたタイプに応じて動的に変更）
  String get _calendarSubtitleText {
    if (_calendarService.currentType == CalendarType.google) {
      return 'Googleカレンダーにイベントを作成';
    } else {
      return 'デバイスのカレンダーにイベントを作成';
    }
  }

  String get _calendarRequirementText {
    if (_calendarService.currentType == CalendarType.google) {
      return 'Googleアカウントでサインインが必要';
    } else {
      return 'カレンダーへのアクセス許可が必要';
    }
  }

  // 通知オプション（ミリ秒）
  static const Map<String, int> _notificationOptions = {
    '10分前': 10 * 60 * 1000,
    '30分前': 30 * 60 * 1000,
    '1時間前': 60 * 60 * 1000,
    '3時間前': 3 * 60 * 60 * 1000,
    '1日前': 24 * 60 * 60 * 1000,
    '1週間前': 7 * 24 * 60 * 60 * 1000,
  };

  @override
  void initState() {
    super.initState();

    if (widget.reminder != null) {
      _nameController = TextEditingController(text: widget.reminder!.name);
      _memoController = TextEditingController(
        text: widget.reminder!.memo ?? '',
      );
      _selectedMillisFromEpoch = widget.reminder!.eventTimeMillis;
      _notifyOnEvent = widget.reminder!.notifyOnEvent;
      _notifyBeforeMillis = widget.reminder!.notifyBeforeMillis;
    } else {
      _nameController = TextEditingController();
      _memoController = TextEditingController();
      _selectedMillisFromEpoch = DateTime.now()
          .add(const Duration(hours: 1))
          .millisecondsSinceEpoch;
      _notifyOnEvent = false;
      _notifyBeforeMillis = null;
    }

    _initializeFavorites();
    _initSpeech();
  }

  /// 音声認識の初期化
  Future<void> _initSpeech() async {
    await _speechService.initialize();

    // ステータス変更を購読
    _statusSubscription = _speechService.statusStream.listen((status) {
      debugPrint('ReminderForm Speech status: $status');
      if (status == 'done' || status == 'notListening') {
        if (mounted) {
          setState(() {
            _isListeningName = false;
            _isListeningMemo = false;
          });
        }
      }
    });
  }

  void _initializeFavorites() {
    try {
      final favorites = _favoriteService.favorites;
      if (favorites.isEmpty) {
        setState(() {
          _hasError = true;
        });
        return;
      }

      _favoriteNames = favorites.map((f) => f.name).toList();
      _favoriteTimezones = favorites.map((f) => f.timezone).toList();
      _hasError = false;
    } catch (e) {
      debugPrint('Error initializing favorites: $e');
      setState(() {
        _hasError = true;
      });
    }
  }

  @override
  void dispose() {
    _statusSubscription?.cancel();
    _nameController.dispose();
    _memoController.dispose();
    super.dispose();
  }

  /// 音声入力を開始/停止
  Future<void> _toggleListening({required bool isName}) async {
    final isListening = isName ? _isListeningName : _isListeningMemo;
    final controller = isName ? _nameController : _memoController;

    if (isListening) {
      await _speechService.stop();
      setState(() {
        if (isName) {
          _isListeningName = false;
        } else {
          _isListeningMemo = false;
        }
      });
    } else {
      if (_speechService.speechEnabled) {
        setState(() {
          // 他のフィールドのリスニングを停止
          _isListeningName = isName;
          _isListeningMemo = !isName;
        });
        await _speechService.listen(
          onResult: (result) {
            final words = result.recognizedWords;
            setState(() {
              controller.text = words;
              controller.selection = TextSelection.fromPosition(
                TextPosition(offset: controller.text.length),
              );
            });
          },
          localeId: 'ja_JP',
          listenFor: const Duration(seconds: 30),
          pauseFor: const Duration(seconds: 3),
        );
      } else {
        // 音声認識が利用できない場合
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('音声認識が利用できません'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    }
  }

  /// TimeConverterWidgetから時刻が変更された時のコールバック
  void _onTimeChanged(int millisFromEpoch) {
    setState(() {
      _selectedMillisFromEpoch = millisFromEpoch;
    });
  }

  /// リマインダーを保存
  Future<void> _saveReminder() async {
    final name = _nameController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('リマインダー名を入力してください')));
      return;
    }

    // 通知を有効にする場合、権限を確認
    if (_notifyOnEvent || _notifyBeforeMillis != null) {
      final hasPermission = await _reminderService.ensureNotificationPermission(
        context,
      );
      if (!hasPermission) {
        // 権限がない場合、通知なしで保存するか確認
        final saveWithoutNotification = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('通知権限がありません'),
            content: const Text(
              '通知権限が許可されていないため、リマインダーの通知を受け取れません。\n\n'
              '通知なしでリマインダーを保存しますか？',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('キャンセル'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('通知なしで保存'),
              ),
            ],
          ),
        );

        if (saveWithoutNotification != true) {
          return; // 保存をキャンセル
        }

        // 通知設定をオフにして保存
        _notifyOnEvent = false;
        _notifyBeforeMillis = null;
      }
    }

    final memo = _memoController.text.trim();

    try {
      Reminder savedReminder;
      if (widget.reminder != null) {
        // 編集モード
        savedReminder = _reminderService
            .createReminderFromCurrentFavorites(
              name: name,
              eventTimeMillis: _selectedMillisFromEpoch,
              memo: memo.isEmpty ? null : memo,
              notifyOnEvent: _notifyOnEvent,
              notifyBeforeMillis: _notifyBeforeMillis,
            )
            .copyWith(id: widget.reminder!.id);

        await _reminderService.updateReminder(savedReminder);
      } else {
        // 新規作成モード
        savedReminder = _reminderService.createReminderFromCurrentFavorites(
          name: name,
          eventTimeMillis: _selectedMillisFromEpoch,
          memo: memo.isEmpty ? null : memo,
          notifyOnEvent: _notifyOnEvent,
          notifyBeforeMillis: _notifyBeforeMillis,
        );
        await _reminderService.addReminder(savedReminder);
      }

      // カレンダーに追加
      if (_addToCalendar && _calendarService.isSignedIn) {
        final calendarSuccess = await _calendarService.addReminderToCalendar(
          reminder: savedReminder,
        );
        if (!calendarSuccess && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('カレンダーへの追加に失敗しましたが、リマインダーは保存されました')),
          );
        }
      }

      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('保存に失敗しました: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // エラー時は常にダイアログ表示
    if (_hasError) {
      return Dialog(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              const Text(
                'お気に入りが登録されていません',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'リマインダーを作成するには、まずお気に入りの地点を登録してください。',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('閉じる'),
              ),
            ],
          ),
        ),
      );
    }

    // レスポンシブ判定
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isDesktop = screenWidth > 600;

    if (isDesktop) {
      // デスクトップ：Dialog形式
      return Dialog(
        child: Container(
          constraints: BoxConstraints(
            maxWidth: 700,
            maxHeight: screenHeight * 0.9, // 画面高さの90%
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(context, isDesktop: true),
              Expanded(
                child: SingleChildScrollView(child: _buildContent(context)),
              ),
              _buildFooter(context, isDesktop: true),
            ],
          ),
        ),
      );
    } else {
      // モバイル：全画面
      return Scaffold(
        appBar: AppBar(
          title: Text(widget.reminder != null ? 'リマインダーを編集' : 'リマインダーを作成'),
          actions: [
            IconButton(
              icon: const Icon(Icons.check),
              onPressed: _saveReminder,
              tooltip: '保存',
            ),
          ],
        ),
        body: SingleChildScrollView(child: _buildContent(context)),
      );
    }
  }

  /// ヘッダー（デスクトップ用）
  Widget _buildHeader(BuildContext context, {required bool isDesktop}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withOpacity(0.1),
        border: Border(
          bottom: BorderSide(color: Theme.of(context).dividerColor),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.notifications_active,
            color: Theme.of(context).primaryColor,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              widget.reminder != null ? 'リマインダーを編集' : 'リマインダーを作成',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context, false),
          ),
        ],
      ),
    );
  }

  /// メインコンテンツ（共通）
  Widget _buildContent(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // リマインダー名・メモ入力エリア
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // リマインダー名
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'リマインダー名',
                  hintText: '例: パリオフィスとの会議、ロンドン出張',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.label_outline),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _isListeningName ? Icons.mic : Icons.mic_none,
                      color: _isListeningName ? Colors.red : null,
                    ),
                    onPressed: () => _toggleListening(isName: true),
                    tooltip: '音声入力',
                  ),
                ),
                autofocus: widget.reminder == null,
              ),
              const SizedBox(height: 16),

              // メモ
              TextField(
                controller: _memoController,
                decoration: InputDecoration(
                  labelText: 'メモ（任意）',
                  hintText: '例: 資料を準備、パスポート確認',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.notes),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _isListeningMemo ? Icons.mic : Icons.mic_none,
                      color: _isListeningMemo ? Colors.red : null,
                    ),
                    onPressed: () => _toggleListening(isName: false),
                    tooltip: '音声入力',
                  ),
                ),
                maxLines: 3,
              ),
            ],
          ),
        ),

        // TimeConverterWidget を組み込み（titleはnull）
        TimeConverterWidget(
          names: _favoriteNames,
          timezones: _favoriteTimezones,
          initialMillis: _selectedMillisFromEpoch,
          onTimeChanged: _onTimeChanged,
          title: null, // タイトルなし
        ),

        // 通知設定
        Padding(
          padding: const EdgeInsets.all(16),
          child: _buildNotificationSettings(isDark),
        ),
      ],
    );
  }

  /// 通知設定ウィジェット
  Widget _buildNotificationSettings(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(
              Icons.notifications_outlined,
              size: 20,
              color: isDark ? Colors.blue.shade300 : Colors.blue.shade700,
            ),
            const SizedBox(width: 8),
            Text(
              '通知設定',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // イベント時刻に通知
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('イベント時刻に通知'),
          subtitle: const Text('設定した時刻に通知を表示'),
          value: _notifyOnEvent,
          onChanged: (value) {
            setState(() {
              _notifyOnEvent = value;
            });
          },
        ),

        const Divider(),

        // 事前通知
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('事前通知'),
          subtitle: Text(
            _notifyBeforeMillis == null
                ? 'なし'
                : _notificationOptions.entries
                      .firstWhere(
                        (e) => e.value == _notifyBeforeMillis,
                        orElse: () => const MapEntry('カスタム', 0),
                      )
                      .key,
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _showPreNotificationDialog(),
        ),

        // Android通知遅延の注意書き
        if (Theme.of(context).platform == TargetPlatform.android)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                border: Border.all(color: Colors.orange.shade200),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 20,
                    color: Colors.orange.shade700,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text('Android端末では、バッテリー最適化により通知が数分以上遅れる場合があります。'),
                  ),
                ],
              ),
            ),
          ),

        // カレンダー連携セクション
        const SizedBox(height: 24),
        Row(
          children: [
            Icon(
              Icons.calendar_month_outlined,
              size: 20,
              color: isDark ? Colors.green.shade300 : Colors.green.shade700,
            ),
            const SizedBox(width: 8),
            Text(
              'カレンダー連携',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // カレンダータイプ選択（複数タイプが利用可能な場合のみ表示）
        if (_calendarService.availableTypes.length > 1)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('カレンダーの種類'),
            subtitle: Text(
              _calendarService.currentType == CalendarType.google
                  ? 'Googleカレンダー'
                  : 'デバイスのカレンダー',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showCalendarTypeDialog(),
          ),

        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('カレンダーに追加'),
          subtitle: Text(
            _calendarService.hasPermission
                ? _calendarSubtitleText
                : _calendarRequirementText,
          ),
          value: _addToCalendar,
          onChanged: _isCalendarLoading
              ? null
              : (value) async {
                  if (value && !_calendarService.isSignedIn) {
                    // サインインが必要
                    setState(() => _isCalendarLoading = true);
                    final success = await _calendarService.signIn();
                    setState(() {
                      _isCalendarLoading = false;
                      _addToCalendar = success;
                    });
                    if (!success && mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('カレンダーへのアクセスが許可されませんでした')),
                      );
                    }
                  } else {
                    setState(() => _addToCalendar = value);
                  }
                },
          secondary: _isCalendarLoading
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : null,
        ),
      ],
    );
  }

  // 5. 事前通知選択ダイアログを追加
  Future<void> _showPreNotificationDialog() async {
    final result = await showDialog<int?>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('事前通知'),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, null),
            child: Row(
              children: [
                Icon(
                  _notifyBeforeMillis == null
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 12),
                const Text('なし'),
              ],
            ),
          ),
          ..._notificationOptions.entries.map((entry) {
            final isSelected = _notifyBeforeMillis == entry.value;
            return SimpleDialogOption(
              onPressed: () => Navigator.pop(context, entry.value),
              child: Row(
                children: [
                  Icon(
                    isSelected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Text(entry.key),
                ],
              ),
            );
          }),
        ],
      ),
    );

    if (result != _notifyBeforeMillis) {
      setState(() {
        _notifyBeforeMillis = result;
      });
    }
  }

  /// カレンダータイプ選択ダイアログ
  Future<void> _showCalendarTypeDialog() async {
    final result = await showDialog<CalendarType>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('カレンダーの種類'),
        children: _calendarService.availableTypes.map((type) {
          final isSelected = _calendarService.currentType == type;
          final label = type == CalendarType.google
              ? 'Googleカレンダー'
              : 'デバイスのカレンダー';
          final subtitle = type == CalendarType.google
              ? 'Googleアカウントにサインインが必要'
              : 'iOS標準/Androidローカルカレンダー';
          return SimpleDialogOption(
            onPressed: () => Navigator.pop(context, type),
            child: Row(
              children: [
                Icon(
                  isSelected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label),
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );

    if (result != null && result != _calendarService.currentType) {
      await _calendarService.setCalendarType(result);
      // タイプ変更時はカレンダー追加をオフに（再認証が必要）
      setState(() {
        _addToCalendar = false;
      });
    }
  }

  /// フッター（デスクトップ用）
  Widget _buildFooter(BuildContext context, {required bool isDesktop}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('キャンセル'),
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: _saveReminder,
            icon: const Icon(Icons.check),
            label: Text(widget.reminder != null ? '更新' : '作成'),
          ),
        ],
      ),
    );
  }
}
