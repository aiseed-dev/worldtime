// lib/widgets/reminder_form_widget.dart
import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:worldtime/features/reminder/models/reminder.dart';
import 'package:worldtime/features/reminder/services/reminder_service.dart';
import 'package:worldtime/features/favorites/services/favorite_service.dart';
import 'package:worldtime/shared/services/speech_service.dart';
import 'package:worldtime/shared/services/calendar_service.dart';
import 'package:worldtime/features/clock/widgets/time_converter_widget.dart';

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
  late int? _notifyBeforeMillis2; // 予備通知

  // カレンダー連携（iOS/Androidのみ）
  final CalendarService _calendarService = CalendarService.instance;

  // デバイスカレンダーが利用可能か判定
  bool get _isCalendarSupported {
    if (kIsWeb) return false;
    return Platform.isIOS || Platform.isAndroid;
  }

  // 通知オプション（ミリ秒）- iOSカレンダー仕様
  static const Map<String, int> _notificationOptions = {
    '予定の時刻': 0, // イベント時に通知
    '5分前': 5 * 60 * 1000,
    '10分前': 10 * 60 * 1000,
    '15分前': 15 * 60 * 1000,
    '30分前': 30 * 60 * 1000,
    '1時間前': 60 * 60 * 1000,
    '2時間前': 2 * 60 * 60 * 1000,
    '1日前': 24 * 60 * 60 * 1000,
    '2日前': 2 * 24 * 60 * 60 * 1000,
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
      _notifyBeforeMillis2 = widget.reminder!.notifyBeforeMillis2;
    } else {
      _nameController = TextEditingController();
      _memoController = TextEditingController();
      _selectedMillisFromEpoch = DateTime.now()
          .add(const Duration(hours: 1))
          .millisecondsSinceEpoch;
      // Androidはデフォルト10分前、iOSは通知なし
      if (!kIsWeb && Platform.isAndroid) {
        _notifyOnEvent = false;
        _notifyBeforeMillis = 10 * 60 * 1000; // 10分前
      } else {
        _notifyOnEvent = false;
        _notifyBeforeMillis = null;
      }
      _notifyBeforeMillis2 = null;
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
      if (widget.reminder != null) {
        // 編集モード: リマインダーの元の都市情報を使用
        _favoriteNames = List.from(widget.reminder!.locationNamesJa);
        _favoriteTimezones = List.from(widget.reminder!.timezones);
        _hasError = false;
      } else {
        // 新規作成モード: 現在のお気に入りを使用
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
      }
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
    if (_isListeningName || _isListeningMemo) {
      _speechService.stop();
    }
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
      if (!mounted) return;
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
            if (!mounted) return;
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

    // iOS/Androidでは保存先選択ダイアログを表示
    final saveDestination = await _showSaveDestinationDialog();
    if (saveDestination == null) return; // キャンセル

    final saveToApp = saveDestination == 'app' || saveDestination == 'both';
    final saveToCalendar =
        saveDestination == 'calendar' || saveDestination == 'both';

    // カレンダーに保存する場合、権限を確認
    if (saveToCalendar && !_calendarService.hasPermission) {
      final granted = await _calendarService.initialize();
      if (!granted) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('カレンダーへのアクセスが許可されませんでした')),
          );
        }
        return;
      }
    }

    if (!mounted) return;

    // これからの予定なのに、設定した通知の時刻がすべて過ぎている場合は知らせる
    // （過ぎた時刻の通知は予約されないため、黙っていると通知が一度も来ない）
    if (saveToApp && (_notifyOnEvent || _notifyBeforeMillis != null)) {
      final nowMillis = DateTime.now().millisecondsSinceEpoch;
      final draft = Reminder(
        eventTimeMillis: _selectedMillisFromEpoch,
        name: name,
        notifyOnEvent: _notifyOnEvent,
        notifyBeforeMillis: _notifyBeforeMillis,
        notifyBeforeMillis2: _notifyBeforeMillis2,
        locationIds: const [],
        locationNamesJa: const [],
        locationNamesEn: const [],
        timezones: const [],
      );
      if (_selectedMillisFromEpoch > nowMillis &&
          !draft.hasUpcomingNotification(nowMillis)) {
        final saveAnyway = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('通知の時刻を過ぎています'),
            content: const Text(
              '設定した通知の時刻はもう過ぎているため、このままでは通知が届きません。\n\n'
              '通知を「予定の時刻」などに変えるには「戻る」を押してください。',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('戻る'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('このまま保存'),
              ),
            ],
          ),
        );
        if (saveAnyway != true) return;
        if (!mounted) return;
      }
    }

    // アプリに保存する場合、通知権限を確認
    if (saveToApp && (_notifyOnEvent || _notifyBeforeMillis != null)) {
      final hasPermission = await _reminderService.ensureNotificationPermission(
        context,
      );
      if (!hasPermission) {
        if (!mounted) return;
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

        if (saveWithoutNotification != true) return;
        _notifyOnEvent = false;
        _notifyBeforeMillis = null;
        _notifyBeforeMillis2 = null;
      }
    }

    final memo = _memoController.text.trim();

    // カレンダーのみに保存する場合はアプリ通知を無効化
    final bool effectiveNotifyOnEvent = saveToCalendar && !saveToApp
        ? false
        : _notifyOnEvent;
    final int? effectiveNotifyBeforeMillis = saveToCalendar && !saveToApp
        ? null
        : _notifyBeforeMillis;
    final int? effectiveNotifyBeforeMillis2 = saveToCalendar && !saveToApp
        ? null
        : _notifyBeforeMillis2;

    try {
      Reminder savedReminder;

      if (saveToApp) {
        // アプリに保存
        if (widget.reminder != null) {
          // 編集モード: 元のリマインダーの都市情報を保持
          savedReminder = widget.reminder!.copyWith(
            name: name,
            eventTimeMillis: _selectedMillisFromEpoch,
            memo: memo.isEmpty ? null : memo,
            notifyOnEvent: effectiveNotifyOnEvent,
            notifyBeforeMillis: effectiveNotifyBeforeMillis,
            notifyBeforeMillis2: effectiveNotifyBeforeMillis2,
          );
          await _reminderService.updateReminder(savedReminder);
        } else {
          // 新規作成: 現在のお気に入りから作成
          savedReminder = _reminderService.createReminderFromCurrentFavorites(
            name: name,
            eventTimeMillis: _selectedMillisFromEpoch,
            memo: memo.isEmpty ? null : memo,
            notifyOnEvent: effectiveNotifyOnEvent,
            notifyBeforeMillis: effectiveNotifyBeforeMillis,
            notifyBeforeMillis2: effectiveNotifyBeforeMillis2,
          );
          await _reminderService.addReminder(savedReminder);
        }
      } else {
        // カレンダーのみに保存する場合
        if (widget.reminder != null) {
          // 編集モード: 元のリマインダーの都市情報を使用
          savedReminder = widget.reminder!.copyWith(
            name: name,
            eventTimeMillis: _selectedMillisFromEpoch,
            memo: memo.isEmpty ? null : memo,
            notifyOnEvent: false,
            notifyBeforeMillis: null,
            notifyBeforeMillis2: null,
          );
        } else {
          // 新規作成
          savedReminder = _reminderService.createReminderFromCurrentFavorites(
            name: name,
            eventTimeMillis: _selectedMillisFromEpoch,
            memo: memo.isEmpty ? null : memo,
            notifyOnEvent: false,
            notifyBeforeMillis: null,
            notifyBeforeMillis2: null,
          );
        }
      }

      // カレンダーに追加
      if (saveToCalendar) {
        final calendarSuccess = await _calendarService.addReminderToCalendar(
          reminder: savedReminder,
        );
        if (!calendarSuccess && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                saveToApp
                    ? 'カレンダーへの追加に失敗しましたが、リマインダーは保存されました'
                    : 'カレンダーへの追加に失敗しました',
              ),
            ),
          );
          if (!saveToApp) return;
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

  /// 保存先選択ダイアログ
  Future<String?> _showSaveDestinationDialog() async {
    // デスクトップ/Webではダイアログをスキップしてアプリに保存
    if (!_isCalendarSupported) return 'app';

    final isEditing = widget.reminder != null;

    return showDialog<String>(
      context: context,
      builder: (context) {
        return SimpleDialog(
          children: [
            ListTile(
              leading: const Icon(Icons.phone_android),
              title: const Text('アプリ内リマインダーとして保存'),
              onTap: () => Navigator.pop(context, 'app'),
            ),
            ListTile(
              leading: const Icon(Icons.calendar_month),
              title: const Text('デバイスカレンダーに保存'),
              onTap: () => Navigator.pop(context, 'calendar'),
            ),
            ListTile(
              leading: const Icon(Icons.check_circle_outline),
              title: const Text('アプリとカレンダー両方に保存'),
              onTap: () => Navigator.pop(context, 'both'),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
              child: Text(
                isEditing
                    ? '※ デバイスカレンダーを選択すると、保存されたイベントは修正されず、このイベントが追加されます。'
                          'また、デバイスカレンダーの通知については既定の設定が適用され、こちらの設定は反映されません。'
                    : '※ デバイスカレンダーの通知については既定の設定が適用され、こちらの設定は反映されません。',
                style: TextStyle(fontSize: 12, color: Colors.amber.shade700),
              ),
            ),
          ],
        );
      },
    );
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

        // 通知
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('通知'),
          subtitle: Text(_getNotificationLabel(_notifyBeforeMillis)),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _showNotificationDialog(isPrimary: true),
        ),

        // 予備の通知（通知が設定されている場合のみ表示）
        if (_notifyBeforeMillis != null) ...[
          const Divider(height: 1),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('予備の通知'),
            subtitle: Text(_getNotificationLabel(_notifyBeforeMillis2)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showNotificationDialog(isPrimary: false),
          ),
        ],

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
      ],
    );
  }

  /// 通知オプションのラベル取得
  String _getNotificationLabel(int? millis) {
    if (millis == null) return 'なし';
    if (millis == 0) return '予定の時刻';
    return _notificationOptions.entries
        .firstWhere(
          (e) => e.value == millis,
          orElse: () => const MapEntry('カスタム', 0),
        )
        .key;
  }

  /// 通知選択ダイアログ
  Future<void> _showNotificationDialog({required bool isPrimary}) async {
    final currentValue = isPrimary ? _notifyBeforeMillis : _notifyBeforeMillis2;

    final result = await showDialog<int?>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(isPrimary ? '通知' : '予備の通知'),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, -1), // -1 = なし
            child: Row(
              children: [
                Icon(
                  currentValue == null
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
            final isSelected = currentValue == entry.value;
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

    if (result != null) {
      setState(() {
        if (isPrimary) {
          _notifyBeforeMillis = result == -1 ? null : result;
          // 通知をなしにした場合、予備通知もクリア
          if (result == -1) _notifyBeforeMillis2 = null;
          // 「予定の時刻」を選択した場合、notifyOnEventをtrueにする
          _notifyOnEvent = result == 0;
        } else {
          _notifyBeforeMillis2 = result == -1 ? null : result;
        }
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
