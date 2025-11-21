import 'package:flutter/material.dart';
import '../models/favorite_data.dart';
import '../models/reminder.dart';
import '../services/favorite_service.dart';
import '../services/reminder_service.dart';
import '../widgets/timezone_header_widget.dart';
import '../widgets/dst_schedule_widget.dart';
import '../widgets/time_table_widget.dart';
import '../widgets/time_converter_widget.dart';
import '../widgets/favorite_button_widget.dart';

class LocationDetailScreen extends StatefulWidget {
  final FavoriteData location;

  const LocationDetailScreen({
    super.key,
    required this.location,
  });

  @override
  State<LocationDetailScreen> createState() => _LocationDetailScreenState();
}

class _LocationDetailScreenState extends State<LocationDetailScreen> {
  int _currentTabIndex = 0;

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
    final data = _prepareData();
    final names = data['names'] as List<String>;
    final timezones = data['timezones'] as List<String>;
    final locations = data['locations'] as List<FavoriteData>;
    final baseLocation = data['baseLocation'] as FavoriteData?;

    // タブごとのボディ
    final List<Widget> tabBodies = [
      // タブ1: 基本情報
      _InfoTab(
        location: widget.location,
        baseLocation: baseLocation,
        names: names,
        timezones: timezones,
      ),
      // タブ2: 時差計算（リマインダー機能付き）
      _TimeCalculatorTab(
        names: names,
        timezones: timezones,
        locations: locations,
      ),
      // 将来追加予定
      // _SunMoonTab(location: widget.location),
      // _MapTab(location: widget.location),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.location.name),
        actions: [
          // お気に入りボタン（自己完結型Widget）
          FavoriteButtonWidget(
            locationId: widget.location.id,
            favoriteData: widget.location,
          ),
        ],
      ),
      body: tabBodies[_currentTabIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentTabIndex,
        onTap: (index) {
          setState(() {
            _currentTabIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.info_outline),
            label: '情報',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.schedule),
            label: '時差計算',
          ),
          // 将来追加予定
          // BottomNavigationBarItem(
          //   icon: Icon(Icons.wb_sunny),
          //   label: '日の出',
          // ),
          // BottomNavigationBarItem(
          //   icon: Icon(Icons.map),
          //   label: '地図',
          // ),
        ],
      ),
    );
  }
}

/// 情報タブ（基本情報、サマータイム、時差早見表）
class _InfoTab extends StatelessWidget {
  final FavoriteData location;
  final FavoriteData? baseLocation;
  final List<String> names;
  final List<String> timezones;

  const _InfoTab({
    required this.location,
    required this.baseLocation,
    required this.names,
    required this.timezones,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // ヘッダー（時計と基本情報）
          TimezoneHeaderWidget(
            location: location,
            baseLocation: baseLocation,
          ),
          // サマータイムスケジュール
          DstScheduleWidget(timezone: location.timezone),
          // 時差早見表
          TimeTableWidget(names: names, timezones: timezones),
          const SizedBox(height: 24),
        ],
      ),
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

  /// TimeConverterWidgetの時刻が変更されたときに呼ばれる
  void _onTimeChanged(int millis) {
    setState(() {
      _currentTimeMillis = millis;
    });
  }

  /// リマインダー作成ダイアログを表示
  Future<void> _showCreateReminderDialog() async {
    final nameController = TextEditingController();

    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('リマインダーを作成'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'イベント名',
                hintText: '例: オンライン会議',
                border: OutlineInputBorder(),
              ),
              autofocus: true,
            ),
            const SizedBox(height: 12),
            Text(
              '選択中の時刻にリマインダーを作成します',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('キャンセル'),
          ),
          TextButton(
            onPressed: () {
              final name = nameController.text.trim();
              if (name.isNotEmpty) {
                Navigator.pop(context, name);
              }
            },
            child: const Text('作成'),
          ),
        ],
      ),
    );

    if (result == null || !mounted) return;

    try {
      // widget.locationsからデータを抽出
      final locationIds = <String>[];
      final locationNamesJa = <String>[];
      final locationNamesEn = <String>[];
      final timezones = <String>[];

      for (final loc in widget.locations) {
        locationIds.add(loc.id);
        locationNamesJa.add(loc.name);
        locationNamesEn.add(loc.nameEn ?? loc.name);
        timezones.add(loc.timezone);
      }

      final reminder = Reminder(
        eventTimeMillis: _currentTimeMillis,
        name: result,
        memo: null,
        notifyOnEvent: false,
        notifyBeforeMillis: null,
        locationIds: locationIds,
        locationNamesJa: locationNamesJa,
        locationNamesEn: locationNamesEn,
        timezones: timezones,
      );

      final reminderService = ReminderService.instance;
      await reminderService.addReminder(reminder);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('リマインダー「$result」を作成しました'),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('リマインダーの作成に失敗しました: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 8),
          TimeConverterWidget(
            names: widget.names,
            timezones: widget.timezones,
            title: "時差計算",
            onTimeChanged: _onTimeChanged,
          ),
          // リマインダー作成ボタン
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}