// lib/navigation/main_screen.dart
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:worldtime/features/clock/screens/world_clock_screen.dart';
import 'package:worldtime/features/location/screens/location_search_screen.dart';
import 'package:worldtime/features/location/screens/country_list_screen.dart';
import 'package:worldtime/features/reminder/screens/reminder_screen.dart';
import 'package:worldtime/core/utils/text_scale_utils.dart';
import 'package:worldtime/shared/widgets/adaptive_controls.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  static const List<Widget> _screens = [
    // 世界時計タブ
    WorldClockScreen(),
    // 主要都市タブ
    LocationSearchScreen(),
    // 国別情報タブ
    CountryListScreen(),
    // リマインダタブ
    ReminderScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _screens),
      // タブ名（機能文字）の拡大に上限を付ける。4 タブを 360dp 幅に並べると
      // 1 タブ 90dp になり、「リマインダー」（12sp×6 字）が 1.15 倍を超えると 2 行に折れる
      bottomNavigationBar: TextScaleUtils.clampedScaling(
        maxScaleFactor: 1.15,
        child: AdaptiveTabBar(
          currentIndex: _selectedIndex,
          onTap: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          items: const [
            AdaptiveTabItem(
              label: '世界時計',
              icon: Icons.schedule_outlined,
              selectedIcon: Icons.schedule,
              cupertinoIcon: CupertinoIcons.clock,
              cupertinoSelectedIcon: CupertinoIcons.clock_fill,
            ),
            AdaptiveTabItem(
              label: '主要都市',
              icon: Icons.location_city_outlined,
              selectedIcon: Icons.location_city,
              cupertinoIcon: CupertinoIcons.building_2_fill,
              cupertinoSelectedIcon: CupertinoIcons.building_2_fill,
            ),
            AdaptiveTabItem(
              label: '国別情報',
              icon: Icons.public_outlined,
              selectedIcon: Icons.public,
              cupertinoIcon: CupertinoIcons.globe,
              cupertinoSelectedIcon: CupertinoIcons.globe,
            ),
            AdaptiveTabItem(
              label: 'リマインダー',
              icon: Icons.notifications_outlined,
              selectedIcon: Icons.notifications,
              cupertinoIcon: CupertinoIcons.bell,
              cupertinoSelectedIcon: CupertinoIcons.bell_fill,
            ),
          ],
        ),
      ),
    );
  }
}
