// screens/alarm_create_screen.dart

import 'package:flutter/material.dart';
import '../services/alarm_service.dart';
import '../services/favorite_service.dart';

class AlarmCreateScreen extends StatefulWidget {
  @override
  _AlarmCreateScreenState createState() => _AlarmCreateScreenState();
}

class _AlarmCreateScreenState extends State<AlarmCreateScreen> {
  final _nameController = TextEditingController();
  final _alarmService = AlarmService.instance;
  final _favoriteService = FavoriteService.instance;

  DateTime _selectedDateTime = DateTime.now().add(Duration(hours: 1));
  bool _useAllFavorites = true;
  Set<String> _selectedFavoriteIds = {};

  @override
  void initState() {
    super.initState();
    // 初期状態：すべてのお気に入りを選択
    _selectedFavoriteIds = Set.from(
      _favoriteService.favorites.map((f) => f.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('アラーム作成'),
        actions: [
          TextButton(
            onPressed: _save,
            child: Text('保存', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          // 名称
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: '名称',
              hintText: '例：パリ旅行、グローバル会議',
            ),
          ),

          SizedBox(height: 24),

          // 日時選択
          Card(
            child: ListTile(
              leading: Icon(Icons.calendar_today),
              title: Text('日時'),
              subtitle: Text(_formatDateTime(_selectedDateTime)),
              onTap: _selectDateTime,
            ),
          ),

          SizedBox(height: 24),

          // お気に入り選択
          Text(
            'お気に入りを選択',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),

          SwitchListTile(
            title: Text('すべてのお気に入りを含める'),
            subtitle: Text('現在のお気に入り全体をスナップショット'),
            value: _useAllFavorites,
            onChanged: (value) {
              setState(() {
                _useAllFavorites = value;
                if (value) {
                  _selectedFavoriteIds = Set.from(
                    _favoriteService.favorites.map((f) => f.id),
                  );
                }
              });
            },
          ),

          if (!_useAllFavorites) ..._buildFavoriteSelection(),

          SizedBox(height: 16),

          // プレビュー
          if (_selectedFavoriteIds.isNotEmpty) ...[
            Text(
              'スナップショット（${_selectedFavoriteIds.length}都市）',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            SizedBox(height: 8),
            ..._buildFavoritePreview(),
          ],
        ],
      ),
    );
  }

  List<Widget> _buildFavoriteSelection() {
    return _favoriteService.favorites.map((favorite) {
      return CheckboxListTile(
        title: Text(favorite.name),
        subtitle: Text(favorite.timezone),
        value: _selectedFavoriteIds.contains(favorite.id),
        onChanged: (value) {
          setState(() {
            if (value == true) {
              _selectedFavoriteIds.add(favorite.id);
            } else {
              _selectedFavoriteIds.remove(favorite.id);
            }
          });
        },
      );
    }).toList();
  }

  List<Widget> _buildFavoritePreview() {
    return _selectedFavoriteIds.map((id) {
      final favorite = _favoriteService.getFavorite(id);
      if (favorite == null) return SizedBox.shrink();

      return ListTile(
        dense: true,
        leading: Icon(Icons.location_city, size: 20),
        title: Text(favorite.name, style: TextStyle(fontSize: 14)),
        subtitle: Text(favorite.timezone, style: TextStyle(fontSize: 12)),
      );
    }).toList();
  }

  String _formatDateTime(DateTime dt) {
    return '${dt.year}/${dt.month}/${dt.day} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _selectDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(Duration(days: 365)),
    );

    if (date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
    );

    if (time == null) return;

    setState(() {
      _selectedDateTime = DateTime(
        date.year, date.month, date.day,
        time.hour, time.minute,
      );
    });
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('名称を入力してください')),
      );
      return;
    }

    if (_selectedFavoriteIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('お気に入りを選択してください')),
      );
      return;
    }
    /*
    // 重複チェック
    if (_alarmService.exists(name)) {
      final overwrite = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('上書き確認'),
          content: Text('「$name」は既に存在します。上書きしますか？'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text('キャンセル'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text('上書き'),
            ),
          ],
        ),
      );

      if (overwrite != true) return;
    }

    // アラーム作成（スナップショット）
    if (_useAllFavorites) {
      await _alarmService.createAlarmFromCurrentFavorites(
        name: name,
        triggerTime: _selectedDateTime,
      );
    } else {
      await _alarmService.createAlarmFromSelectedFavorites(
        name: name,
        triggerTime: _selectedDateTime,
        selectedFavoriteIds: _selectedFavoriteIds.toList(),
      );
    }
    */

    Navigator.pop(context, true);
  }
}
