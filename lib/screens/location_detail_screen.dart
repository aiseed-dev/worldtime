import 'package:flutter/material.dart';
import '../models/favorite_data.dart';
import '../services/favorite_service.dart';
import '../widgets/timezone_header_widget.dart';
import '../widgets/dst_schedule_widget.dart';
import '../widgets/time_table_widget.dart';
import '../widgets/time_converter_widget.dart';
import '../widgets/favorite_button_widget.dart';

class LocationDetailScreen extends StatelessWidget {
  final FavoriteData location;

  const LocationDetailScreen({
    super.key,
    required this.location,
  });

  Map<String, dynamic> _prepareData() {
    // お気に入りを取得
    final favorites = FavoriteService.instance.favorites;

    // TimeConverter用のnamesとtimezonesを作成（重複を除外）
    final names = <String>[location.name];
    final timezones = <String>[location.timezone];

    for (final favorite in favorites) {
      // locationと重複しないものだけ追加
      if (favorite.id != location.id) {
        names.add(favorite.name);
        timezones.add(favorite.timezone);
      }
    }

    return {
      'names': names,
      'timezones': timezones,
      'baseLocation': favorites.isNotEmpty ? favorites[0]: null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final data = _prepareData();
    final names = data['names'] as List<String>;
    final timezones = data['timezones'] as List<String>;
    final baseLocation = data['baseLocation'] as FavoriteData?;

    return Scaffold(
      appBar: AppBar(
        title: Text(location.name),
        actions: [
          // お気に入りボタン（自己完結型Widget）
          FavoriteButtonWidget(
            locationId: location.id,
            favoriteData: location,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ヘッダー（時計と基本情報）
            TimezoneHeaderWidget(
              location: location,
              baseLocation: baseLocation,
            ),
            // サマータイムスケジュール
            DstScheduleWidget(timezone: location.timezone),
            TimeTableWidget(names: names, timezones: timezones),
            // 時刻変換
            TimeConverterWidget(
              names: names,
              timezones: timezones,
              title: "時差変換",
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}