// lib/screens/main_screen.dart
import 'package:flutter/material.dart';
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
        tabs: const [
          Tab(icon: Icon(Icons.schedule), text: '世界時計'),
          Tab(icon: Icon(Icons.location_city), text: '主要都市'),
          Tab(icon: Icon(Icons.public), text: '国別情報'),
          Tab(icon: Icon(Icons.notifications), text: 'リマインダー'),
        ],
      ),
    );
  }
}