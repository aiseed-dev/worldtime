import 'dart:io';
import 'package:worldtime/core/constants/layout_breakpoints.dart';
import 'package:worldtime/shared/widgets/ad_slot_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:worldtime/features/favorites/models/favorite_data.dart';
import 'package:worldtime/features/reminder/models/reminder.dart';
import 'package:worldtime/features/favorites/services/favorite_service.dart';
import 'package:worldtime/features/reminder/services/reminder_service.dart';
import 'package:worldtime/shared/services/calendar_service.dart';
import 'package:worldtime/shared/services/tts_service.dart';
import 'package:worldtime/shared/utils/timezone_utils.dart';
import 'package:worldtime/features/clock/widgets/timezone_header_widget.dart';
import 'package:worldtime/features/clock/widgets/dst_schedule_widget.dart';
import 'package:worldtime/features/clock/widgets/time_table_widget.dart';
import 'package:worldtime/features/clock/widgets/time_converter_widget.dart';
import 'package:worldtime/features/favorites/widgets/favorite_button_widget.dart';
import 'package:worldtime/features/ephemeris/widgets/ephemeris_tab_widget.dart';

class LocationDetailScreen extends StatefulWidget {
  final FavoriteData location;

  const LocationDetailScreen({super.key, required this.location});

  @override
  State<LocationDetailScreen> createState() => _LocationDetailScreenState();
}

class _LocationDetailScreenState extends State<LocationDetailScreen> {
  int _currentTabIndex = 0;
  final TtsService _ttsService = TtsService.instance;

  @override
  void initState() {
    super.initState();
    _ttsService.addListener(_onTtsStateChanged);
  }

  @override
  void dispose() {
    _ttsService.removeListener(_onTtsStateChanged);
    super.dispose();
  }

  void _onTtsStateChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  /// この地点の情報を読み上げ
  Future<void> _speakLocationInfo() async {
    if (!_ttsService.isEnabled) {
      return;
    }

    // 読み上げ中なら停止
    if (_ttsService.isSpeaking) {
      await _ttsService.stop();
      return;
    }

    try {
      final location = tz.getLocation(widget.location.timezone);
      final now = DateTime.now();
      final localTime = tz.TZDateTime.from(now, location);

      // 日付
      final dateText = '${localTime.month}月${localTime.day}日';

      // 曜日
      const weekdays = ['月曜日', '火曜日', '水曜日', '木曜日', '金曜日', '土曜日', '日曜日'];
      final weekdayText = weekdays[localTime.weekday - 1];

      // 時刻
      final timeText = TtsService.formatTimeForSpeech(
        localTime.hour,
        localTime.minute,
      );

      // タイムゾーン情報を取得（既存のユーティリティ関数を使用）
      final utcOffsetText = getUtcOffsetSpeechText(
        widget.location.timezone,
        now.millisecondsSinceEpoch,
      );
      final tzInfo = getTimezoneDisplayInfo(widget.location.timezone);
      final dstText = tzInfo.isDst ? '、サマータイム中' : '';

      // 基準地点（お気に入りの最初）との時差を計算
      final favorites = FavoriteService.instance.favorites;
      String timeDiffText = '';

      if (favorites.isNotEmpty && favorites[0].id != widget.location.id) {
        final baseLocation = tz.getLocation(favorites[0].timezone);
        final baseTime = tz.TZDateTime.from(now, baseLocation);
        final diffMinutes =
            localTime.timeZoneOffset.inMinutes -
            baseTime.timeZoneOffset.inMinutes;

        if (diffMinutes == 0) {
          timeDiffText = '、${favorites[0].name}と同じ時刻';
        } else {
          timeDiffText =
              '、${favorites[0].name}との時差${TtsService.formatTimeDifferenceForSpeech(diffMinutes)}';
        }
      }

      // 読み上げテキストを構築
      // 例: 「ニューヨーク、12月27日金曜日、0時35分、協定世界時より5時間遅れています、サマータイム中、東京との時差マイナス14時間」
      final speechText =
          '${widget.location.name}、$dateText$weekdayText、$timeText、$utcOffsetText$dstText$timeDiffText';

      await _ttsService.speak(speechText);
    } catch (e) {
      await _ttsService.speak(widget.location.name);
    }
  }

  Map<String, dynamic> _prepareData() {
    // お気に入りを取得
    final favorites = FavoriteService.instance.favorites;

    // TimeConverter用のnamesとtimezonesを作成（重複を除外）
    final names = <String>[widget.location.name];
    final timezones = <String>[widget.location.timezone];
    final locations = <FavoriteData>[widget.location]; // 対象地点を最初に追加

    for (final favorite in favorites) {
      // locationと重複しないものだけ追加
      if (favorite.id != widget.location.id) {
        names.add(favorite.name);
        timezones.add(favorite.timezone);
        locations.add(favorite); // FavoriteDataも追加
      }
    }

    return {
      'names': names,
      'timezones': timezones,
      'locations': locations,
      'baseLocation': favorites.isNotEmpty ? favorites[0] : null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final data = _prepareData();
    final names = data['names'] as List<String>;
    final timezones = data['timezones'] as List<String>;
    final locations = data['locations'] as List<FavoriteData>;
    final baseLocation = data['baseLocation'] as FavoriteData?;

    // タブごとのボディ
    final List<Widget> tabBodies = [
      // タブ1: 基本情報
      _InfoTab(location: widget.location, baseLocation: baseLocation),
      // タブ2: 時差早見表
      _TimeTableTab(names: names, timezones: timezones),
      // タブ3: 時差計算（リマインダー機能付き）
      _TimeCalculatorTab(
        names: names,
        timezones: timezones,
        locations: locations,
      ),
      // タブ4: 太陽と月（日の出/日の入り、月齢）
      EphemerisTabWidget(location: widget.location),
    ];

    return Scaffold(
      appBar: AppBar(
        title: GestureDetector(
          onTap: _speakLocationInfo,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  widget.location.name,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              // TTS 有効時にスピーカーアイコンを表示
              if (_ttsService.isEnabled) ...[
                const SizedBox(width: 8),
                Icon(
                  _ttsService.isSpeaking
                      ? Icons.volume_up
                      : Icons.volume_up_outlined,
                  size: 20,
                  color: _ttsService.isSpeaking
                      ? Colors.blue
                      : (isDark ? Colors.white70 : Colors.grey[600]),
                ),
              ],
            ],
          ),
        ),
        actions: [
          // お気に入りボタン（自己完結型Widget）
          FavoriteButtonWidget(
            locationId: widget.location.id,
            favoriteData: widget.location,
          ),
        ],
      ),
      body: tabBodies[_currentTabIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentTabIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentTabIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.info_outlined),
            selectedIcon: Icon(Icons.info),
            label: '情報',
          ),
          NavigationDestination(
            icon: Icon(Icons.table_chart_outlined),
            selectedIcon: Icon(Icons.table_chart),
            label: '時差早見表',
          ),
          NavigationDestination(
            icon: Icon(Icons.schedule_outlined),
            selectedIcon: Icon(Icons.schedule),
            label: '時差計算',
          ),
          NavigationDestination(
            icon: Icon(Icons.wb_twilight_outlined),
            selectedIcon: Icon(Icons.wb_twilight),
            label: '太陽と月',
          ),
        ],
      ),
    );
  }
}

/// 情報タブ（基本情報、サマータイム）
class _InfoTab extends StatelessWidget {
  final FavoriteData location;
  final FavoriteData? baseLocation;

  const _InfoTab({required this.location, required this.baseLocation});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // カード3枚（時計ヘッダー / 地点情報 / サマータイム）
    final header = TimezoneHeaderWidget(
      location: location,
      baseLocation: baseLocation,
    );
    final infoCard = _buildInfoCard(context, isDark);
    final dstCard = DstScheduleWidget(timezone: location.timezone);

    // 幅クラスに応じてカラム数を切り替える（ui-design-rules参照）
    // compact/medium: 1カラム / expanded: 2カラム / wide以上: 3カラム
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        if (width >= kBreakpointWide) {
          // 3カラム: 時計 | 地点情報 | サマータイム+広告
          return SingleChildScrollView(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: header),
                Expanded(child: infoCard),
                Expanded(
                  child: Column(
                    children: [dstCard, const AdSlotWidget()],
                  ),
                ),
              ],
            ),
          );
        }

        if (width >= kBreakpointExpanded) {
          // 2カラム: 時計 | 地点情報+サマータイム+広告
          return SingleChildScrollView(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: header),
                Expanded(
                  child: Column(
                    children: [
                      infoCard,
                      dstCard,
                      const AdSlotWidget(),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        // 1カラム（スマホ）
        return SingleChildScrollView(
          child: Column(
            children: [header, infoCard, dstCard, const SizedBox(height: 24)],
          ),
        );
      },
    );
  }

  /// 地点情報カードを構築
  Widget _buildInfoCard(BuildContext context, bool isDark) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            _buildInfoRow(
              context: context,
              icon: '📍',
              label: '国/住所',
              value: location.address ?? '',
              isDark: isDark,
            ),
            const Divider(height: 1),
            _buildInfoRow(
              context: context,
              icon: '🌐',
              label: 'Address (English)',
              value: location.addressEn ?? '',
              isDark: isDark,
            ),
            const Divider(height: 1),
            _buildInfoRow(
              context: context,
              icon: '🌍',
              label: 'IANA タイムゾーン',
              value: location.timezone,
              isDark: isDark,
            ),
            const Divider(height: 1),
            _buildInfoRow(
              context: context,
              icon: '🗺️',
              label: '緯度/経度',
              value:
                  '${location.latitude.toStringAsFixed(4)}°${location.latitude >= 0 ? 'N' : 'S'}, ${location.longitude.abs().toStringAsFixed(4)}°${location.longitude >= 0 ? 'E' : 'W'}',
              isDark: isDark,
            ),
            // メモは null または空文字の場合は非表示
            if (location.memo != null && location.memo!.isNotEmpty) ...[
              const Divider(height: 1),
              _buildInfoRow(
                context: context,
                icon: '📝',
                label: 'メモ',
                value: location.memo!,
                isDark: isDark,
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// カード内の情報行を構築
  Widget _buildInfoRow({
    required BuildContext context,
    required String icon,
    required String label,
    required String value,
    required bool isDark,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(icon, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? const Color(0xFFB8B0CC)
                        : const Color(0xFF6B5B95),
                  ),
                ),
                const SizedBox(height: 4),
                Text(value, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 時差早見表タブ
class _TimeTableTab extends StatelessWidget {
  final List<String> names;
  final List<String> timezones;

  const _TimeTableTab({required this.names, required this.timezones});

  @override
  Widget build(BuildContext context) {
    // UTCを追加したリストを作成
    final namesPlusUTC = [...names, 'UTC'];
    final timezonesPlusUTC = [...timezones, 'UTC'];

    // 広い画面では最大幅で中央寄せし、間延びを防ぐ（ui-design-rules参照）
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth < kContentMaxWidth
            ? constraints.maxWidth
            : kContentMaxWidth;
        return SingleChildScrollView(
          child: Center(
            child: SizedBox(
              width: width,
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  TimeTableWidget(
                    names: namesPlusUTC,
                    timezones: timezonesPlusUTC,
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// 時差計算タブ（リマインダー機能付き）
class _TimeCalculatorTab extends StatefulWidget {
  final List<String> names;
  final List<String> timezones;
  final List<FavoriteData> locations;

  const _TimeCalculatorTab({
    required this.names,
    required this.timezones,
    required this.locations,
  });

  @override
  State<_TimeCalculatorTab> createState() => _TimeCalculatorTabState();
}

class _TimeCalculatorTabState extends State<_TimeCalculatorTab> {
  // TimeConverterWidgetから受け取る現在の時刻
  int _currentTimeMillis = DateTime.now().millisecondsSinceEpoch;

  // 編集可能な地点リスト
  late List<FavoriteData> _editableLocations;

  @override
  void initState() {
    super.initState();
    _editableLocations = List.from(widget.locations);
  }

  @override
  void didUpdateWidget(covariant _TimeCalculatorTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 親から渡されるlocationsが変わった場合、地点リストをリセット
    if (oldWidget.locations != widget.locations) {
      _editableLocations = List.from(widget.locations);
    }
  }

  /// TimeConverterWidgetの時刻が変更されたときに呼ばれる
  void _onTimeChanged(int millis) {
    setState(() {
      _currentTimeMillis = millis;
    });
  }

  /// 本格的なリマインダー作成画面を表示
  Future<void> _showCreateReminderDialog() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => _ReminderCreateScreen(
          locations: _editableLocations,
          eventTimeMillis: _currentTimeMillis,
        ),
      ),
    );

    if (result == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('リマインダーを作成しました'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // 編集可能な地点リストからnames/timezonesを生成
    final names = _editableLocations.map((loc) => loc.name).toList();
    final timezones = _editableLocations.map((loc) => loc.timezone).toList();

    // 広い画面では最大幅で中央寄せし、間延びを防ぐ（ui-design-rules参照）
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth < kContentMaxWidth
            ? constraints.maxWidth
            : kContentMaxWidth;
        return SingleChildScrollView(
          child: Center(
            child: SizedBox(
              width: width,
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  TimeConverterWidget(
                    key: ValueKey(
                      _editableLocations.map((l) => l.id).join(','),
                    ),
                    names: names,
                    timezones: timezones,
                    title: "時差計算",
                    onTimeChanged: _onTimeChanged,
                  ),
                  // リマインダー作成ボタン
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _showCreateReminderDialog,
                        icon: const Icon(Icons.add_alert),
                        label: const Text('この時刻でリマインダーを作成'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}

/// リマインダー作成画面
class _ReminderCreateScreen extends StatefulWidget {
  final List<FavoriteData> locations;
  final int eventTimeMillis;

  const _ReminderCreateScreen({
    required this.locations,
    required this.eventTimeMillis,
  });

  @override
  State<_ReminderCreateScreen> createState() => _ReminderCreateScreenState();
}

class _ReminderCreateScreenState extends State<_ReminderCreateScreen> {
  final _nameController = TextEditingController();
  final _memoController = TextEditingController();

  late List<FavoriteData> _selectedLocations;

  bool _notifyOnEvent = false;
  int? _notifyBeforeMillis;
  int? _notifyBeforeMillis2; // 予備通知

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
    _selectedLocations = List.from(widget.locations);
    // Androidはデフォルト10分前
    if (!kIsWeb && Platform.isAndroid) {
      _notifyBeforeMillis = 10 * 60 * 1000;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _memoController.dispose();
    super.dispose();
  }

  /// 地点を削除
  void _removeLocation(int index) {
    if (_selectedLocations.length <= 1) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('最低1つの地点が必要です')));
      return;
    }
    setState(() {
      _selectedLocations.removeAt(index);
    });
  }

  /// 地点の並べ替え
  void _reorderLocations(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) newIndex--;
      final item = _selectedLocations.removeAt(oldIndex);
      _selectedLocations.insert(newIndex, item);
    });
  }

  /// 通知選択ダイアログを表示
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

  /// プラットフォーム判定
  bool get _isCalendarSupported {
    if (kIsWeb) return false;
    return Platform.isIOS || Platform.isAndroid;
  }

  /// 保存先選択ダイアログ
  Future<String?> _showSaveDestinationDialog() async {
    if (!_isCalendarSupported) return 'app';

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
                '※ デバイスカレンダーの通知については既定の設定が適用され、こちらの設定は反映されません。',
                style: TextStyle(fontSize: 12, color: Colors.amber.shade700),
              ),
            ),
          ],
        );
      },
    );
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

    // 保存先選択ダイアログを表示
    final saveDestination = await _showSaveDestinationDialog();
    if (saveDestination == null) return;

    final saveToApp = saveDestination == 'app' || saveDestination == 'both';
    final saveToCalendar =
        saveDestination == 'calendar' || saveDestination == 'both';

    final calendarService = CalendarService.instance;

    // カレンダーに保存する場合、権限を確認
    if (saveToCalendar && !calendarService.hasPermission) {
      final granted = await calendarService.initialize();
      if (!granted) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('カレンダーへのアクセスが許可されませんでした')));
        }
        return;
      }
    }

    if (!mounted) return;

    // アプリに保存する場合、通知権限を確認
    if (saveToApp && (_notifyOnEvent || _notifyBeforeMillis != null)) {
      final reminderService = ReminderService.instance;
      final hasPermission = await reminderService.ensureNotificationPermission(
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
      // 選択された地点からデータを抽出
      final locationIds = <String>[];
      final locationNamesJa = <String>[];
      final locationNamesEn = <String>[];
      final timezones = <String>[];

      for (final loc in _selectedLocations) {
        locationIds.add(loc.id);
        locationNamesJa.add(loc.name);
        locationNamesEn.add(loc.nameEn ?? loc.name);
        timezones.add(loc.timezone);
      }

      final reminder = Reminder(
        eventTimeMillis: widget.eventTimeMillis,
        name: name,
        memo: memo.isEmpty ? null : memo,
        notifyOnEvent: effectiveNotifyOnEvent,
        notifyBeforeMillis: effectiveNotifyBeforeMillis,
        notifyBeforeMillis2: effectiveNotifyBeforeMillis2,
        locationIds: locationIds,
        locationNamesJa: locationNamesJa,
        locationNamesEn: locationNamesEn,
        timezones: timezones,
      );

      // アプリに保存
      if (saveToApp) {
        final reminderService = ReminderService.instance;
        await reminderService.addReminder(reminder);
      }

      // カレンダーに追加
      if (saveToCalendar) {
        final calendarSuccess = await calendarService.addReminderToCalendar(
          reminder: reminder,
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('リマインダーの作成に失敗しました: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('リマインダーを作成'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _saveReminder,
            tooltip: '保存',
          ),
        ],
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          child: Column(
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
                      decoration: const InputDecoration(
                        labelText: 'リマインダー名',
                        hintText: '例: パリオフィスとの会議',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.label_outline),
                      ),
                      autofocus: true,
                    ),
                    const SizedBox(height: 16),

                    // メモ
                    TextField(
                      controller: _memoController,
                      decoration: const InputDecoration(
                        labelText: 'メモ（任意）',
                        hintText: '例: 資料を準備',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.notes),
                      ),
                      maxLines: 2,
                    ),
                  ],
                ),
              ),

              // 地点リスト
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Icon(
                      Icons.place,
                      size: 20,
                      color: isDark
                          ? Colors.blue.shade300
                          : Colors.blue.shade700,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '地点（${_selectedLocations.length}件）',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              // ReorderableListView
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  border: Border.all(color: Theme.of(context).dividerColor),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ReorderableListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  buildDefaultDragHandles: false,
                  itemCount: _selectedLocations.length,
                  onReorder: _reorderLocations,
                  itemBuilder: (context, index) {
                    final location = _selectedLocations[index];
                    return ListTile(
                      key: ValueKey(location.id),
                      leading: ReorderableDragStartListener(
                        index: index,
                        child: const Icon(Icons.drag_handle),
                      ),
                      title: Text(
                        location.name,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        location.timezone,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      trailing: IconButton(
                        icon: Icon(
                          Icons.close,
                          color: _selectedLocations.length > 1
                              ? Colors.red.shade400
                              : Colors.grey,
                        ),
                        onPressed: _selectedLocations.length > 1
                            ? () => _removeLocation(index)
                            : null,
                        tooltip: '削除',
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 24),

              // 通知設定
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.notifications_outlined,
                          size: 20,
                          color: isDark
                              ? Colors.blue.shade300
                              : Colors.blue.shade700,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '通知設定',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // 通知
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('通知'),
                      subtitle: Text(
                        _getNotificationLabel(_notifyBeforeMillis),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _showNotificationDialog(isPrimary: true),
                    ),

                    // 予備の通知（通知が設定されている場合のみ表示）
                    if (_notifyBeforeMillis != null) ...[
                      const Divider(height: 1),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('予備の通知'),
                        subtitle: Text(
                          _getNotificationLabel(_notifyBeforeMillis2),
                        ),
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
                            color: isDark
                                ? Colors.orange.shade900.withOpacity(0.3)
                                : Colors.orange.shade50,
                            border: Border.all(color: Colors.orange.shade200),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.info_outline,
                                size: 20,
                                color: isDark
                                    ? Colors.orange.shade300
                                    : Colors.orange.shade700,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Android端末では、バッテリー最適化により通知が数分以上遅れる場合があります。',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isDark
                                        ? Colors.orange.shade200
                                        : Colors.orange.shade900,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
