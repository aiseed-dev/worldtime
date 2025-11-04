// lib/screens/alarm_list_screen.dart
import 'package:flutter/material.dart';
import '../widgets/alarm_list_widget.dart';

class AlarmListScreen extends StatelessWidget {
  const AlarmListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: const [
              AlarmListWidget(),
            ],
          ),
        ),
      ),
    );
  }
}