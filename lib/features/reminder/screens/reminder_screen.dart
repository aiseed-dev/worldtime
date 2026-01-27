// lib/screens/reminder_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:worldtime/features/reminder/models/reminder.dart';
import 'package:worldtime/features/reminder/services/reminder_service.dart';
import 'package:worldtime/features/reminder/widgets/reminder_form_widget.dart';
import 'package:worldtime/features/reminder/widgets/reminder_detail_widget.dart';
import 'package:worldtime/core/utils/text_scale_utils.dart';
import 'package:worldtime/features/settings/screens/about_screen.dart';
import 'package:worldtime/features/ephemeris/utils/japanese_calendar_utils.dart';

class ReminderScreen extends StatefulWidget {
  const ReminderScreen({super.key});

  @override
  State<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen> {
  final ReminderService _reminderService = ReminderService.instance;
  bool _isInitialized = false;
  bool _hasError = false;
  Timer? _updateTimer;
  List<Reminder> _reminders = [];

  @override
  void initState() {
    super.initState();
    _initializeService();
    // 1分ごとに画面を更新
    _updateTimer = Timer.periodic(const Duration(seconds: 60), (timer) {
      if (mounted) {
        _loadReminders();
      }
    });
  }

  @override
  void dispose() {
    _updateTimer?.cancel();
    super.dispose();
  }

  Future<void> _initializeService() async {
    try {
      await _reminderService.initialize();
      if (mounted) {
        await _loadReminders();
        setState(() {
          _isInitialized = true;
        });
      }
    } catch (e) {
      debugPrint('Error initializing ReminderService: $e');
      if (mounted) {
        setState(() {
          _hasError = true;
          _isInitialized = true;
        });
      }
    }
  }

  /// リマインダーを読み込み
  Future<void> _loadReminders() async {
    try {
      final reminders = await _reminderService.getAllReminders(ascending: true);
      if (mounted) {
        setState(() {
          _reminders = reminders;
        });
      }
    } catch (e) {
      debugPrint('Error loading reminders: $e');
    }
  }

  /// リマインダー作成画面を表示
  Future<void> _showCreateReminderDialog() async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const ReminderFormWidget(),
    );

    if (result == true && mounted) {
      await _loadReminders();
    }
  }

  /// リマインダー編集画面を表示
  Future<void> _showEditReminderDialog(Reminder reminder) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => ReminderFormWidget(reminder: reminder),
    );

    if (result == true && mounted) {
      await _loadReminders();
    }
  }

  /// リマインダー詳細を表示
  void _showReminderDetail(Reminder reminder) {
    showDialog(
      context: context,
      builder: (context) => ReminderDetailWidget(
        reminder: reminder,
        onEdit: () => _showEditReminderDialog(reminder),
        onDelete: () => _loadReminders(),
      ),
    );
  }

  /// リマインダー削除確認
  Future<void> _confirmDelete(Reminder reminder) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('削除確認'),
        content: Text('「${reminder.name}」を削除しますか?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('キャンセル'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('削除', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true && reminder.id != null) {
      try {
        await _reminderService.deleteReminder(reminder.id!);
        if (mounted) {
          await _loadReminders();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('削除に失敗しました: $e')));
        }
      }
    }
  }

  /// テキスト形式でフォーマット
  String _formatReminderText(Reminder reminder) {
    final buffer = StringBuffer();
    buffer.writeln(reminder.name);

    if (reminder.memo != null && reminder.memo!.isNotEmpty) {
      buffer.writeln(reminder.memo);
    }
    buffer.writeln();

    for (int i = 0; i < reminder.timezones.length; i++) {
      try {
        final tzLocation = tz.getLocation(reminder.timezones[i]);
        final time = tz.TZDateTime.fromMillisecondsSinceEpoch(
          tzLocation,
          reminder.eventTimeMillis,
        );
        final nameJa = reminder.locationNamesJa[i];
        buffer.writeln(
          '$nameJa: ${DateFormat('yyyy/MM/dd HH:mm').format(time)}',
        );
      } catch (e) {
        debugPrint('Error formatting location: $e');
      }
    }

    return buffer.toString();
  }

  /// クリップボードにコピー
  void _copyToClipboard(Reminder reminder) {
    final text = _formatReminderText(reminder);
    Clipboard.setData(ClipboardData(text: text));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('コピーしました'), duration: Duration(seconds: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 初期化中はローディング表示
    if (!_isInitialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // エラーが発生した場合
    if (_hasError) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              const Text('読み込みに失敗しました', style: TextStyle(fontSize: 16)),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _isInitialized = false;
                    _hasError = false;
                  });
                  _initializeService();
                },
                child: const Text('再試行'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('リマインダー'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showCreateReminderDialog,
            tooltip: 'リマインダーを追加',
          ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AboutScreen()),
              );
            },
            tooltip: 'About & 設定',
          ),
        ],
      ),
      body: Column(
        children: [
          // 今日の暦情報
          _buildTodayCalendarCard(),
          // リマインダーリスト
          Expanded(
            child: _reminders.isEmpty
                ? _buildEmptyState()
                : _buildReminderList(_reminders),
          ),
        ],
      ),
    );
  }

  /// 今日の暦情報カード
  Widget _buildTodayCalendarCard() {
    final today = DateTime.now();
    final dateFormat = DateFormat('M月d日(E)', 'ja');

    // 六曜
    final rokuyo = JapaneseCalendarUtils.calculateRokuyo(today);

    // 七十二候
    final season72 = JapaneseCalendarUtils.getCurrentSeason72(today);

    // 二十四節気（当日かどうか）
    final solarTerm = JapaneseCalendarUtils.getSolarTermForDate(today);

    // 現在の二十四節気の期間
    final currentSolarTerm = JapaneseCalendarUtils.getCurrentSolarTerm(today);

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 日付と六曜
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 20),
                const SizedBox(width: 8),
                Text(
                  dateFormat.format(today),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: _getRokuyoColor(rokuyo.name, isDark),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    rokuyo.name,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: _getRokuyoTextColor(rokuyo.name, isDark),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // 二十四節気
            if (solarTerm != null) ...[
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      '節気',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.orange,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${solarTerm.name}（${solarTerm.nameReading}）',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 4),
            ] else if (currentSolarTerm != null) ...[
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '節気',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${currentSolarTerm.name}（${currentSolarTerm.nameReading}）',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
              const SizedBox(height: 4),
            ],
            // 七十二候
            if (season72 != null) ...[
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      '候',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${season72.name}（${season72.nameReading}）',
                      style: const TextStyle(fontSize: 13),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// 六曜の背景色を取得
  Color _getRokuyoColor(String name, bool isDark) {
    switch (name) {
      case '大安':
        return isDark ? Colors.red.shade900 : Colors.red.shade50;
      case '仏滅':
        return isDark ? Colors.grey.shade800 : Colors.grey.shade200;
      case '赤口':
        return isDark ? Colors.orange.shade900 : Colors.orange.shade50;
      case '先勝':
      case '先負':
      case '友引':
      default:
        return isDark ? Colors.blue.shade900 : Colors.blue.shade50;
    }
  }

  /// 六曜のテキスト色を取得
  Color _getRokuyoTextColor(String name, bool isDark) {
    switch (name) {
      case '大安':
        return isDark ? Colors.red.shade200 : Colors.red.shade700;
      case '仏滅':
        return isDark ? Colors.grey.shade400 : Colors.grey.shade700;
      case '赤口':
        return isDark ? Colors.orange.shade200 : Colors.orange.shade700;
      case '先勝':
      case '先負':
      case '友引':
      default:
        return isDark ? Colors.blue.shade200 : Colors.blue.shade700;
    }
  }

  /// 空の状態
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_none, size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            'リマインダーがありません',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '右上の「+」ボタンから\nリマインダーを追加できます',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  /// リマインダーリスト
  Widget _buildReminderList(List<Reminder> reminders) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: reminders.length,
      itemBuilder: (context, index) => _buildReminderCard(reminders[index]),
    );
  }

  /// リマインダーカード
  Widget _buildReminderCard(Reminder reminder) {
    final dateFormat = DateFormat('MM/dd (E) HH:mm', 'ja');
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return TextScaleUtils.clampedScaling(
      maxScaleFactor: 1.3,
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: InkWell(
          onTap: () => _showReminderDetail(reminder),
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 上段：アイコン + リマインダー名 + メニュー
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // アイコン
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: reminder.isPast
                            ? (isDark
                                  ? Colors.grey.shade800
                                  : Colors.grey.withOpacity(0.1))
                            : (isDark ? Colors.blue.shade900 : Colors.blue.shade50),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        reminder.isPast ? Icons.event_busy : Icons.event_available,
                        color: reminder.isPast
                            ? (isDark ? Colors.grey.shade500 : Colors.grey.shade600)
                            : (isDark ? Colors.blue.shade300 : Colors.blue.shade700),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    // リマインダー名
                    Expanded(
                      child: Text(
                        reminder.name,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: reminder.isPast
                              ? (isDark
                                    ? Colors.grey.shade500
                                    : Colors.grey.shade600)
                              : null,
                        ),
                      ),
                    ),
                    // メニューボタン
                    PopupMenuButton<String>(
                      onSelected: (value) {
                        switch (value) {
                          case 'copy':
                            _copyToClipboard(reminder);
                            break;
                          case 'edit':
                            _showEditReminderDialog(reminder);
                            break;
                          case 'delete':
                            _confirmDelete(reminder);
                            break;
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'copy',
                          child: Row(
                            children: [
                              Icon(Icons.copy, size: 20),
                              SizedBox(width: 8),
                              Text('コピー'),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit, size: 20),
                              SizedBox(width: 8),
                              Text('編集'),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete, size: 20, color: Colors.red),
                              SizedBox(width: 8),
                              Text('削除', style: TextStyle(color: Colors.red)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // 下段：各都市の時刻（全幅）
                ...List.generate(reminder.timezones.length, (i) {
                  try {
                    final tzLocation = tz.getLocation(reminder.timezones[i]);
                    final tzTime = tz.TZDateTime.fromMillisecondsSinceEpoch(
                      tzLocation,
                      reminder.eventTimeMillis,
                    );
                    final nameJa = reminder.locationNamesJa[i];
                    final isFirst = i == 0;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              nameJa,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: isFirst
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                                color: isFirst
                                    ? (isDark
                                          ? Colors.blue.shade300
                                          : Colors.blue.shade700)
                                    : Theme.of(context).textTheme.bodyMedium?.color,
                              ),
                            ),
                          ),
                          Text(
                            dateFormat.format(tzTime),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: isFirst
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                              color: isFirst
                                  ? (isDark
                                        ? Colors.blue.shade300
                                        : Colors.blue.shade700)
                                  : Theme.of(context).textTheme.bodyMedium?.color,
                            ),
                          ),
                        ],
                      ),
                    );
                  } catch (e) {
                    return const SizedBox.shrink();
                  }
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
