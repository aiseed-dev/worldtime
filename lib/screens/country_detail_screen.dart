/// 国別詳細画面 Country_detail_screen.dart
library;

import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/material.dart';
import 'package:timezone/timezone.dart' as tz;
import '../models/favorite_data.dart';
import '../widgets/country_timezone_clock.dart';
import 'location_detail_screen.dart';

class CountryDetailScreen extends StatefulWidget {
  final String countryCode;

  const CountryDetailScreen({super.key, required this.countryCode});

  @override
  State<CountryDetailScreen> createState() => _CountryDetailScreenState();
}

class _CountryDetailScreenState extends State<CountryDetailScreen> {
  Map<String, dynamic>? _countryData;
  final Map<String, Map<String, dynamic>> _locationDataCache = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCountryData();
  }

  Future<void> _loadCountryData() async {
    final String jsonString = await rootBundle.loadString(
      'assets/country/${widget.countryCode}.json',
    );
    final Map<String, dynamic> data = json.decode(jsonString);

    // 全てのタイムゾーンの地点データを事前に読み込み
    final timezones = data['timezones'] as List;
    for (final group in timezones) {
      final tzList = group['timezones'] as List;
      for (final tz in tzList) {
        final timezoneName = tz['name'] as String;
        final locationData = await _loadLocationName(timezoneName);
        if (locationData != null) {
          _locationDataCache[timezoneName] = locationData;
        }
      }
    }

    setState(() {
      _countryData = data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.countryCode)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final countryName = _countryData!['name_ja'].toString().isNotEmpty
        ? _countryData!['name_ja']
        : _countryData!['name_en'];

    return Scaffold(
      appBar: AppBar(title: Text('$countryName (${widget.countryCode})')),
      body: ListView(
        children: [
          // セクション1: タイムゾーン一覧（時計表示）
          _buildTimezonesSection(),

          const Divider(height: 32),

          // セクション2: コメント表示
          _buildCommentsSection(),

          const Divider(height: 32),

          // セクション3: 複数タイムゾーンと歴史的タイムゾーン
          _buildDetailedTimezonesSection(),
        ],
      ),
    );
  }

  /// セクション1: タイムゾーン一覧（時計表示）
  Widget _buildTimezonesSection() {
    final timezones = _countryData!['timezones'] as List;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            '現在のタイムゾーン',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
        ...timezones.map((group) {
          final tzList = group['timezones'] as List;
          // 代表として最初のタイムゾーンを表示
          final mainTz = tzList[0];
          final timezoneName = mainTz['name'] as String;

          // キャッシュから地点データを取得
          final locationData = _locationDataCache[timezoneName];
          final displayName =
              locationData?['name'] ?? _formatTimezoneName(timezoneName);
          final isDst = _checkIsDst(timezoneName);

          return InkWell(
            onTap: () => _navigateToLocationDetail(timezoneName),
            child: CountryTimezoneClock(
              timezoneName: timezoneName,
              displayName: displayName,
              comment: group['comment'] ?? '',
              hasDst: group['hasDst'] ?? false,
              isDst: isDst,
            ),
          );
        }),
      ],
    );
  }

  /// 地点データから日本語名を読み込み
  Future<Map<String, dynamic>?> _loadLocationName(String timezoneName) async {
    try {
      final filePath = 'assets/locations/$timezoneName.json';
      final String jsonString = await rootBundle.loadString(filePath);
      final Map<String, dynamic> locationJson = json.decode(jsonString);
      return locationJson;
    } catch (e) {
      return null;
    }
  }

  /// タイムゾーン名をフォーマット（フォールバック用）
  String _formatTimezoneName(String timezoneName) {
    final parts = timezoneName.split('/');
    if (parts.length >= 2) {
      return parts.last.replaceAll('_', ' ');
    }
    return timezoneName;
  }

  /// 現在サマータイム中かチェック
  bool _checkIsDst(String timezoneName) {
    try {
      final location = tz.getLocation(timezoneName);
      final now = tz.TZDateTime.now(location);
      return now.timeZone.isDst;
    } catch (e) {
      return false;
    }
  }

  /// 地点詳細画面に遷移
  Future<void> _navigateToLocationDetail(String timezoneName) async {
    try {
      // タイムゾーン名からファイルパスを構築（例: Asia/Tokyo -> assets/locations/Asia/Tokyo.json）
      final filePath = 'assets/locations/$timezoneName.json';

      // JSONファイルを読み込み
      final String jsonString = await rootBundle.loadString(filePath);
      final Map<String, dynamic> locationJson = json.decode(jsonString);

      // FavoriteDataに変換
      final favoriteData = FavoriteData.fromLocationData(locationJson);

      // LocationDetailScreenに遷移
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => LocationDetailScreen(location: favoriteData),
          ),
        );
      }
    } catch (e) {
      // エラーハンドリング
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('地点データの読み込みに失敗しました: $timezoneName'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  /// セクション2: コメント表示
  Widget _buildCommentsSection() {
    final countryComment = _countryData!['country_comment'].toString();
    final timezones = _countryData!['timezones'] as List;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'タイムゾーン情報',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          // 国全体のコメント
          if (countryComment.isNotEmpty) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '概要',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(countryComment),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // 各タイムゾーングループのコメント
          ...timezones.asMap().entries.map((entry) {
            final index = entry.key;
            final group = entry.value;
            final comment = group['comment'].toString();

            if (comment.isEmpty) return const SizedBox.shrink();

            final tzList = group['timezones'] as List;
            final mainTz = tzList[0];

            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mainTz['name'],
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(comment),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  /// セクション3: 複数タイムゾーンと歴史的タイムゾーン
  Widget _buildDetailedTimezonesSection() {
    final timezones = _countryData!['timezones'] as List;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'タイムゾーン詳細',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          ...timezones.asMap().entries.map((entry) {
            final index = entry.key;
            final group = entry.value;
            final tzList = group['timezones'] as List;

            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'グループ ${index + 1}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // オフセット情報
                    _buildOffsetInfo(group),

                    const SizedBox(height: 12),

                    // タイムゾーン一覧
                    const Text(
                      'タイムゾーン:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    ...tzList.map((tz) {
                      return Padding(
                        padding: const EdgeInsets.only(left: 16, top: 4),
                        child: Row(
                          children: [
                            const Icon(Icons.access_time, size: 16),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tz['name'],
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  if (tz['comment'].toString().isNotEmpty)
                                    Text(
                                      tz['comment'],
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildOffsetInfo(Map<String, dynamic> group) {
    final offsets = group['offset'] as List;
    final hasDst = group['hasDst'] as bool;

    return Row(
      children: [
        Icon(
          hasDst ? Icons.wb_sunny : Icons.access_time,
          size: 20,
          color: hasDst ? Colors.orange : Colors.blue,
        ),
        const SizedBox(width: 8),
        Text(
          offsets
              .map((o) {
                final hours = (o as int) / 3600000;
                return 'UTC${hours >= 0 ? '+' : ''}${hours.toStringAsFixed(1).replaceAll('.0', '')}';
              })
              .join(' / '),
        ),
        if (hasDst) ...[
          const SizedBox(width: 8),
          const Text('(サマータイムあり)', style: TextStyle(fontSize: 12)),
        ],
      ],
    );
  }
}
