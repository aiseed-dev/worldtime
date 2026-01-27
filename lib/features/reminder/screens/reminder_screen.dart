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
import 'package:worldtime/features/favorites/services/favorite_service.dart';
import 'package:worldtime/core/utils/text_scale_utils.dart';
import 'package:worldtime/features/settings/screens/about_screen.dart';
import 'package:worldtime/features/ephemeris/utils/japanese_calendar_utils.dart';

class ReminderScreen extends StatefulWidget {
  const ReminderScreen({super.key});

  @override
  State<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen>
    with SingleTickerProviderStateMixin {
  final ReminderService _reminderService = ReminderService.instance;
  final FavoriteService _favoriteService = FavoriteService.instance;
  bool _isInitialized = false;
  bool _hasError = false;
  Timer? _updateTimer;
  List<Reminder> _reminders = [];

  late TabController _tabController;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _initializeService();
    // 1分ごとに画面を更新
    _updateTimer = Timer.periodic(const Duration(seconds: 60), (timer) {
      if (mounted) {
        _loadReminders();
        setState(() {}); // 日付が変わった場合に暦を更新
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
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
      final reminders =
          await _reminderService.getAllReminders(ascending: true);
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
      const SnackBar(
          content: Text('コピーしました'), duration: Duration(seconds: 2)),
    );
  }

  /// 日付選択
  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
      locale: const Locale('ja'),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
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
        title: const Text('暦 & イベント'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.auto_awesome), text: '暦'),
            Tab(icon: Icon(Icons.event), text: 'イベント'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showCreateReminderDialog,
            tooltip: 'イベントを追加',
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
      body: TabBarView(
        controller: _tabController,
        children: [
          // 暦タブ
          _buildCalendarTab(),
          // イベントタブ
          _buildEventsTab(),
        ],
      ),
    );
  }

  /// 暦タブを構築
  Widget _buildCalendarTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 日付選択
          _buildDateSelector(),
          const SizedBox(height: 12),
          // 暦情報
          _buildCalendarInfo(),
        ],
      ),
    );
  }

  /// 日付選択部分
  Widget _buildDateSelector() {
    final dateFormat = DateFormat('yyyy年M月d日(E)', 'ja');
    final isToday = _isSameDay(_selectedDate, DateTime.now());

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: () {
                setState(() {
                  _selectedDate =
                      _selectedDate.subtract(const Duration(days: 1));
                });
              },
            ),
            Expanded(
              child: GestureDetector(
                onTap: _selectDate,
                child: Column(
                  children: [
                    Text(
                      dateFormat.format(_selectedDate),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                      textAlign: TextAlign.center,
                    ),
                    if (!isToday)
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _selectedDate = DateTime.now();
                          });
                        },
                        child: const Text('今日に戻る'),
                      ),
                  ],
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: () {
                setState(() {
                  _selectedDate = _selectedDate.add(const Duration(days: 1));
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  /// 暦情報を構築
  Widget _buildCalendarInfo() {
    final date = _selectedDate;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // お気に入り0番目のタイムゾーンを取得
    final favorites = _favoriteService.favorites;
    final location = favorites.isNotEmpty
        ? tz.getLocation(favorites[0].timezone)
        : null;

    // 暦データを取得
    final year = date.year;
    final month = date.month;
    final day = date.day;
    final lunarDateInfo =
        JapaneseCalendarUtils.getLunarDateInfo(year, month, day, location: location);
    final rokuyo =
        JapaneseCalendarUtils.calculateRokuyo(year, month, day, location: location);
    final eto = JapaneseCalendarUtils.calculateEto(year, month, day);
    final junichoku = JapaneseCalendarUtils.calculateJunichoku(year, month, day);
    final nijuhashiShuku = JapaneseCalendarUtils.calculateNijuhashiShuku(year, month, day);
    final nijushichiShuku =
        JapaneseCalendarUtils.calculateNijushichiShuku(year, month, day);
    final kyusei = JapaneseCalendarUtils.calculateKyusei(year, month, day);
    final solarTerm = JapaneseCalendarUtils.getSolarTermForDate(year, month, day);
    final currentSolarTerm = JapaneseCalendarUtils.getCurrentSolarTerm(year, month, day);
    final season72 = JapaneseCalendarUtils.getCurrentSeason72(year, month, day);
    final rekichu = JapaneseCalendarUtils.calculateRekichu(year, month, day);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 旧暦
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '旧暦',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const Divider(),
                Row(
                  children: [
                    Text(
                      lunarDateInfo.displayString,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '(${lunarDateInfo.month}月${lunarDateInfo.day}日)',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        // 主要な暦注
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '主要な暦注',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const Divider(),
                _buildCalendarRow('六曜', rokuyo.name, '[${rokuyo.nameReading}]',
                    rokuyo.description, _getRokuyoColor(rokuyo.name, isDark)),
                _buildCalendarRow('日干支', eto.kanshi, '[${eto.kanshiReading}]',
                    null, null),
                _buildCalendarRow(
                    '十二直',
                    junichoku.name,
                    '[${junichoku.nameReading}]',
                    '${junichoku.fortune}. ${junichoku.description}',
                    _getFortuneColor(junichoku.fortune, isDark)),
                _buildCalendarRow(
                    '二十八宿',
                    nijuhashiShuku.name,
                    '[${nijuhashiShuku.nameReading}]',
                    nijuhashiShuku.description,
                    null),
                _buildCalendarRow(
                    '二十七宿',
                    nijushichiShuku.name,
                    '[${nijushichiShuku.nameReading}]',
                    nijushichiShuku.description,
                    null),
                _buildCalendarRow('日家九星', kyusei.name,
                    '[${kyusei.nameReading}]', null, null),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        // 二十四節気・七十二候
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '季節',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const Divider(),
                if (solarTerm != null)
                  _buildHighlightRow(
                    '二十四節気',
                    solarTerm.name,
                    '[${solarTerm.nameReading}]',
                    solarTerm.description,
                    Colors.orange,
                    isDark,
                  )
                else
                  _buildCalendarRow(
                      '二十四節気',
                      currentSolarTerm.name,
                      '[${currentSolarTerm.nameReading}]',
                      currentSolarTerm.description,
                      null),
                _buildCalendarRow('七十二候', season72.name,
                    '[${season72.nameReading}]', season72.description, null),
              ],
            ),
          ),
        ),
        // 暦注（選日）
        if (rekichu.isNotEmpty) ...[
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '選日・暦注',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const Divider(),
                  ...rekichu.map((r) => _buildRekichuRow(r, isDark)),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  /// 暦の行を構築
  Widget _buildCalendarRow(String label, String value, String reading,
      String? description, Color? bgColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 72,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (bgColor != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: bgColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          value,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      )
                    else
                      Text(
                        value,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        reading,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                if (description != null)
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade500,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// ハイライト行を構築
  Widget _buildHighlightRow(String label, String value, String reading,
      String? description, Color color, bool isDark) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(isDark ? 0.2 : 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 72,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      value,
                      style:
                          TextStyle(fontWeight: FontWeight.bold, color: color),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      reading,
                      style: TextStyle(
                        fontSize: 11,
                        color: color.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
                if (description != null)
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 11,
                      color: color.withOpacity(0.8),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 暦注行を構築
  Widget _buildRekichuRow(RekichuData rekichu, bool isDark) {
    final color = rekichu.isGood ? Colors.green : Colors.red;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: color.withOpacity(isDark ? 0.3 : 0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              rekichu.name,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '[${rekichu.nameReading}]',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                  ),
                ),
                Text(
                  rekichu.description,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
        ],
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

  /// 吉凶の色を取得
  Color? _getFortuneColor(String fortune, bool isDark) {
    if (fortune.contains('大吉')) {
      return isDark ? Colors.red.shade900 : Colors.red.shade50;
    } else if (fortune.contains('凶')) {
      return isDark ? Colors.grey.shade800 : Colors.grey.shade200;
    }
    return null;
  }

  /// イベントタブを構築
  Widget _buildEventsTab() {
    return _reminders.isEmpty ? _buildEmptyState() : _buildReminderList(_reminders);
  }

  /// 空の状態
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.event_note, size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            'イベントがありません',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '右上の「+」ボタンから\nイベントを追加できます',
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
                            : (isDark
                                ? Colors.blue.shade900
                                : Colors.blue.shade50),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        reminder.isPast
                            ? Icons.event_busy
                            : Icons.event_available,
                        color: reminder.isPast
                            ? (isDark
                                ? Colors.grey.shade500
                                : Colors.grey.shade600)
                            : (isDark
                                ? Colors.blue.shade300
                                : Colors.blue.shade700),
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
                                    : Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.color,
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
                                  : Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.color,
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
