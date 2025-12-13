// lib/screens/main_screen.dart
import 'package:flutter/material.dart';
import '../utils/text_scale_utils.dart';
import 'world_clock_screen.dart';
import 'location_search_screen.dart';
import 'country_list_screen.dart';
import 'reminder_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: TabBarView(
        controller: _tabController,
        children: [
          // 世界時計タブ
          WorldClockScreen(),

          // 主要都市タブ
          const LocationSearchScreen(),

          // 国別情報タブ
          const CountryListScreen(),

          // アラームタブ
          const ReminderScreen(),
        ],
      ),
      bottomNavigationBar: TabBar(
        controller: _tabController,
        tabs: [
          Tab(
            icon: const Icon(Icons.schedule),
            child: TextScaleUtils.noScaling(
              child: const Text('世界時計'),
            ),
          ),
          Tab(
            icon: const Icon(Icons.location_city),
            child: TextScaleUtils.noScaling(
              child: const Text('主要都市'),
            ),
          ),
          Tab(
            icon: const Icon(Icons.public),
            child: TextScaleUtils.noScaling(
              child: const Text('国別情報'),
            ),
          ),
          Tab(
            icon: const Icon(Icons.notifications),
            child: TextScaleUtils.noScaling(
              child: const Text('リマインダー'),
            ),
          ),
        ],
      ),
    );
  }
}