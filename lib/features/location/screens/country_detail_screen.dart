/// 国別詳細画面 Country_detail_screen.dart
library;

import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/material.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:worldtime/core/services/country_time_system_service.dart';
import 'package:worldtime/features/clock/screens/country_history_screen.dart';
import 'package:worldtime/features/clock/screens/timezone_history_screen.dart';
import 'package:worldtime/shared/widgets/speak_button.dart';
import 'package:worldtime/features/favorites/models/favorite_data.dart';
import 'package:worldtime/features/clock/widgets/country_timezone_clock.dart';
import 'package:worldtime/shared/services/tts_service.dart';
import 'package:worldtime/shared/utils/timezone_history.dart';
import 'package:worldtime/shared/utils/timezone_utils.dart';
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
  bool _loadError = false;
  bool _hasTimeSystem = false;
  final TtsService _ttsService = TtsService.instance;

  @override
  void initState() {
    super.initState();
    _loadCountryData();
  }

  /// 国の情報を読み上げ
  Future<void> _speakCountryInfo() async {
    if (!_ttsService.isEnabled) {
      return;
    }

    if (_ttsService.isSpeaking) {
      await _ttsService.stop();
      return;
    }

    final countryName = _countryData!['name_ja'].toString().isNotEmpty
        ? _countryData!['name_ja']
        : _countryData!['name_en'];

    final timezones = _countryData!['timezones'] as List;
    final timezoneCount = timezones.length;

    // 最初のタイムゾーンの現在時刻を取得
    final firstGroup = timezones[0];
    final firstTz = (firstGroup['timezones'] as List)[0];
    final timezoneName = firstTz['name'] as String;

    // 地点名を取得（キャッシュから、なければタイムゾーン名から生成）
    final locationData = _locationDataCache[timezoneName];
    final locationName =
        locationData?['name'] ?? _formatTimezoneName(timezoneName);

    String speechText = '$countryName。';

    try {
      final location = tz.getLocation(timezoneName);
      final now = DateTime.now();
      final localTime = tz.TZDateTime.from(now, location);
      final timeText = TtsService.formatTimeForSpeech(
        localTime.hour,
        localTime.minute,
      );

      // タイムゾーン情報
      final tzInfo = getTimezoneDisplayInfo(timezoneName);

      // 7カ国には詳細説明を使用、それ以外は従来のタイムゾーン数を案内
      final countryGuidance = _getCountrySpecificGuidance(widget.countryCode);

      if (timezoneCount == 1) {
        // 単一タイムゾーンの国は時差情報も読み上げ
        final utcInfo = getUtcOffsetSpeechText(
          timezoneName,
          now.millisecondsSinceEpoch,
        );
        if (tzInfo.hasDst) {
          // サマータイム制度がある国
          if (tzInfo.isDst) {
            // サマータイム期間中
            speechText += '現在は、サマータイム期間で、$utcInfo。現在時刻$timeText。';
          } else {
            // 標準時
            speechText += '現在は、標準時で、$utcInfo。現在時刻$timeText。';
          }
        } else {
          // サマータイム制度がない国
          speechText += '$utcInfo。現在時刻$timeText。';
        }
      } else if (countryGuidance.isNotEmpty) {
        // 複雑なタイムゾーンを持つ7カ国は詳細説明で代替
        speechText += '$locationName時間、$timeText。$countryGuidance';
      } else {
        // 複数タイムゾーン（7カ国以外）は、タイムゾーン数+都市名+UTC時差情報
        final utcInfo = getUtcOffsetSpeechText(
          timezoneName,
          now.millisecondsSinceEpoch,
        );
        speechText += '$timezoneCount個のタイムゾーンがあります。$locationName時間、';
        if (tzInfo.hasDst) {
          // サマータイム制度がある国
          if (tzInfo.isDst) {
            // サマータイム期間中
            speechText += '現在は、サマータイム期間で、$utcInfo。現在時刻$timeText。';
          } else {
            // 標準時
            speechText += '現在は、標準時で、$utcInfo。現在時刻$timeText。';
          }
        } else {
          // サマータイム制度がない国
          speechText += '$utcInfo。現在時刻$timeText。';
        }
      }
    } catch (e) {
      // タイムゾーン情報取得に失敗した場合
    }

    await _ttsService.speak(speechText);
  }

  /// 複雑なタイムゾーンを持つ7カ国の詳細音声案内を取得
  String _getCountrySpecificGuidance(String countryCode) {
    switch (countryCode) {
      case 'US':
        return '東から順に、東部時間、中部時間、山岳部時間、太平洋時間、アラスカ時間、ハワイ時間があります。'
            '東海岸とハワイでは6時間の時差があります。'
            'ほとんどの地域でサマータイムを実施していますが、ハワイとアリゾナ州では実施していません。';
      case 'AU':
        return '東部、中部、西部の3つの時間帯に分かれ、東西で3時間の時差があります。'
            'サマータイムは南東部の州のみで実施。'
            'クイーンズランド州、西オーストラリア州、ノーザンテリトリーでは実施していません。'
            'ロード・ハウ島では30分だけ進めるサマータイムを採用しています。';
      case 'BR':
        return '本土には3つのタイムゾーンがあり、東西で2時間の時差があります。'
            'サンパウロやリオデジャネイロなど主要都市はUTCマイナス3時間。'
            'アマゾン地域はマイナス4時間、最西端のアクレ州はマイナス5時間です。'
            'サマータイムは2019年に廃止されました。';
      case 'CA':
        return '州や準州が時刻を決めていて、東西の時差は、冬は3時間半、夏は4時間半です。'
            'ニューファンドランドは30分単位のオフセットを採用しています。'
            'ブリティッシュコロンビア州の大部分、アルバータ州、マニトバ州などは、2026年に時計の切り替えをやめました。';
      case 'ID':
        return '東西約5100キロに広がる島国で、3つのタイムゾーンがあります。'
            'ジャカルタなど西部はUTCプラス7時間、バリ島など中部はプラス8時間、'
            'パプア地域など東部はプラス9時間です。サマータイムはありません。';
      case 'MX':
        return '4つのタイムゾーンがあり、東西で3時間の時差があります。'
            '首都メキシコシティは中部時間、カンクンは東部時間を採用。'
            'サマータイムはアメリカ国境沿いとバハカリフォルニア州のみで実施しています。';
      case 'RU':
        return '世界最多の11のタイムゾーンがあり、東西で10時間の時差があります。'
            'カリーニングラードのUTCプラス2から、カムチャツカのプラス12まで広がっています。'
            'サマータイムは2011年に廃止され、2014年に通年標準時へ移行しました。';
      default:
        return '';
    }
  }

  Future<void> _loadCountryData() async {
    try {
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

      final system = await CountryTimeSystemService.systemOf(
        widget.countryCode,
      );

      if (!mounted) return;
      setState(() {
        _countryData = data;
        _hasTimeSystem = system != null;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading country data for ${widget.countryCode}: $e');
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _loadError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.countryCode)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_loadError || _countryData == null) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.countryCode)),
        body: const Center(child: Text('国データの読み込みに失敗しました')),
      );
    }

    final countryName = _countryData!['name_ja'].toString().isNotEmpty
        ? _countryData!['name_ja']
        : _countryData!['name_en'];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '$countryName (${widget.countryCode})',
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          SpeakButton(onPressed: _speakCountryInfo, tooltip: '国の情報を読み上げる'),
        ],
      ),
      body: ListView(
        children: [
          // 変更の歴史（国の制度と、地域ごとの記録）への入口。
          // このアプリの特徴なので、時計の多い国でも見えるように最初に置く
          const SizedBox(height: 8),
          _buildHistoryTile(),

          // セクション1: タイムゾーン一覧（時計表示）
          _buildTimezonesSection(),

          // セクション2: コメント表示（コメントがある場合のみDividerも表示）
          _buildCommentsSection(),

          // セクション3: 複数タイムゾーンと歴史的タイムゾーン
          _buildDetailedTimezonesSection(),

          // タイムゾーンマップセクション（複数タイムゾーンがある国のみ）
          _buildTimezoneMapSection(),

          // 地図セクション（最後に表示）
          _buildMapSection(),
        ],
      ),
    );
  }

  /// タイムゾーンマップセクション（複数タイムゾーンがある国のみ）
  Widget _buildTimezoneMapSection() {
    // タイムゾーンマップがある国リスト
    const timezoneMapCountries = ['AU', 'BR', 'CA', 'ID', 'MX', 'RU', 'US'];

    if (!timezoneMapCountries.contains(widget.countryCode)) {
      return const SizedBox.shrink();
    }

    final mapPath = 'assets/country/timezone_maps/${widget.countryCode}.png';
    final countryName = _countryData!['name_ja'].toString().isNotEmpty
        ? _countryData!['name_ja']
        : _countryData!['name_en'];

    // 著作権情報（作者名を含む）
    final copyrightInfo = _getTimezoneMapAttribution(widget.countryCode);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'タイムゾーンマップ',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => _openFullScreenTimezoneMap(mapPath, countryName),
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    mapPath,
                    width: double.infinity,
                    fit: BoxFit.fitWidth,
                    errorBuilder: (context, error, stackTrace) {
                      return const SizedBox.shrink();
                    },
                  ),
                ),
                Positioned(
                  right: 8,
                  bottom: 8,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.zoom_in,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$copyrightInfo - タップで拡大',
            style: TextStyle(fontSize: 10, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  /// タイムゾーンマップの著作権情報を取得
  String _getTimezoneMapAttribution(String countryCode) {
    switch (countryCode) {
      case 'US':
        return 'Wikimedia Commons (パブリックドメイン)';
      case 'AU':
        return 'Tmaj333w, CC BY-SA 4.0, via Wikimedia Commons';
      case 'BR':
        return 'Hamjamguy & Heitordp, CC BY-SA 4.0, via Wikimedia Commons';
      case 'CA':
        return 'MapGrid, CC BY-SA 4.0, via Wikimedia Commons';
      case 'ID':
        return 'Flix11, CC BY-SA 4.0, via Wikimedia Commons';
      case 'MX':
        return 'RicHard-59, CC BY-SA 4.0, via Wikimedia Commons';
      case 'RU':
        return 'Sycewicz, CC BY-SA 4.0, via Wikimedia Commons';
      default:
        return 'Wikimedia Commons';
    }
  }

  /// タイムゾーンマップを全画面で拡大表示
  void _openFullScreenTimezoneMap(String mapPath, String countryName) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => _FullScreenTimezoneMapView(
          mapPath: mapPath,
          title: '$countryName タイムゾーンマップ',
        ),
      ),
    );
  }

  /// 地図セクション
  Widget _buildMapSection() {
    final mapPath = 'assets/country/maps/${widget.countryCode}.jpg';
    final countryName = _countryData!['name_ja'].toString().isNotEmpty
        ? _countryData!['name_ja']
        : _countryData!['name_en'];

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '地図',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => _openFullScreenMap(mapPath, countryName),
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    mapPath,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      // 地図がない場合は何も表示しない
                      return const SizedBox.shrink();
                    },
                  ),
                ),
                Positioned(
                  right: 8,
                  bottom: 8,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.zoom_in,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '出典: CIA World Factbook (パブリックドメイン) - タップで拡大',
            style: TextStyle(fontSize: 10, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  /// 地図を全画面で拡大表示
  void _openFullScreenMap(String mapPath, String countryName) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            _FullScreenMapView(mapPath: mapPath, title: countryName),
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

          return InkWell(
            onTap: () => _navigateToLocationDetail(timezoneName),
            child: CountryTimezoneClock(
              timezoneName: timezoneName,
              displayName: displayName,
              comment: group['comment'] ?? '',
            ),
          );
        }),
      ],
    );
  }

  /// 変更の歴史への入口
  Widget _buildHistoryTile() => Card(
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    clipBehavior: Clip.antiAlias,
    child: ListTile(
      leading: Icon(
        Icons.history,
        color: Theme.of(context).colorScheme.primary,
      ),
      title: const Text('変更の歴史'),
      subtitle: Text(_hasTimeSystem ? '国の制度の特徴と、時刻の変更の記録' : '時刻の変更の記録'),
      trailing: const Icon(Icons.chevron_right),
      onTap: _openHistory,
    ),
  );

  /// 制度の説明がなく、地点も 1 つだけの国は、その地点の歴史をすぐに開く
  void _openHistory() {
    final groups = [
      for (final group in _countryData!['timezones'] as List)
        (
          title: (group['comment'] ?? '').toString().trim(),
          places: [
            for (final zone in group['timezones'] as List)
              (
                timezone: zone['name'] as String,
                name: placeNameWithState(
                  (_locationDataCache[zone['name']]?['name'] ??
                          _formatTimezoneName(zone['name'] as String))
                      as String,
                  _locationDataCache[zone['name']]?['state_name'] as String?,
                ),
              ),
          ],
        ),
    ];
    final places = [for (final group in groups) ...group.places];
    final nameJa = _countryData!['name_ja'].toString();

    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => places.length == 1 && !_hasTimeSystem
            ? TimezoneHistoryScreen(timezone: places.first.timezone)
            : CountryHistoryScreen(
                countryCode: widget.countryCode,
                countryName: nameJa.isNotEmpty
                    ? nameJa
                    : _countryData!['name_en'].toString(),
                groups: groups,
              ),
      ),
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

    // コメントがない場合は何も表示しない
    if (countryComment.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 32),
        Padding(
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
            ],
          ),
        ),
      ],
    );
  }

  /// セクション3: 歴史的タイムゾーン
  Widget _buildDetailedTimezonesSection() {
    final timezones = _countryData!['timezones'] as List;

    // タイムゾーングループが1つしかない場合は表示しない
    if (timezones.length <= 1 && timezones[0]['timezones'].length <= 1) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '歴史的タイムゾーン',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          ...timezones.asMap().entries.map((entry) {
            final group = entry.value;
            final tzList = group['timezones'] as List;
            final groupComment = group['comment']?.toString() ?? '';

            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // グループコメントがあれば表示
                    if (groupComment.isNotEmpty) ...[
                      Text(
                        groupComment,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],

                    // オフセット情報
                    _buildOffsetInfo(group),

                    const SizedBox(height: 12),

                    // タイムゾーン一覧
                    const Text(
                      'タイムゾーン:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    ...tzList.map((tz) {
                      final timezoneName = tz['name'] as String;
                      final tzComment = tz['comment']?.toString() ?? '';

                      return InkWell(
                        onTap: () => _navigateToLocationDetail(timezoneName),
                        child: Padding(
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
                                      timezoneName,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w500,
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.primary,
                                      ),
                                    ),
                                    if (tzComment.isNotEmpty)
                                      Text(
                                        tzComment,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right,
                                size: 20,
                                color: Colors.grey,
                              ),
                            ],
                          ),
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
    // 国データの写しは制度が変わると古くなるので、タイムゾーンのデータから出す
    final timezone = (group['timezones'] as List).first['name'] as String;
    final offsets = getUpcomingOffsets(timezone);

    return Row(
      children: [
        Icon(
          Icons.access_time,
          size: 20,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            offsets.map(formatUtcOffset).join(' / '),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

/// 地図の全画面表示ウィジェット
class _FullScreenMapView extends StatelessWidget {
  final String mapPath;
  final String title;

  const _FullScreenMapView({required this.mapPath, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: InteractiveViewer(
        constrained: false,
        minScale: 0.5,
        maxScale: 6.0,
        boundaryMargin: const EdgeInsets.all(100),
        child: Center(
          child: Image.asset(
            mapPath,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Center(
                child: Text(
                  '地図を読み込めませんでした',
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// タイムゾーンマップの全画面表示ウィジェット
class _FullScreenTimezoneMapView extends StatelessWidget {
  final String mapPath;
  final String title;

  const _FullScreenTimezoneMapView({
    required this.mapPath,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: InteractiveViewer(
        constrained: false,
        minScale: 0.5,
        maxScale: 6.0,
        boundaryMargin: const EdgeInsets.all(100),
        child: Center(
          child: Image.asset(
            mapPath,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Center(
                child: Text(
                  'マップを読み込めませんでした',
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
