import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../models/searched_location.dart';
import '../services/location_service.dart';
import '../services/favorite_service.dart';
import '../widgets/favorite_button_widget.dart';
import 'country_detail_screen.dart';
import 'location_detail_screen.dart';


class LocationSearchScreen extends StatefulWidget {
  const LocationSearchScreen({super.key});

  @override
  State<LocationSearchScreen> createState() => _LocationSearchScreenState();
}

class _LocationSearchScreenState extends State<LocationSearchScreen> {
  String? _selectedFilter;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  // あいうえおフィルター + 漢字
  static const List<String> _kanaFilters = [
    'ア', 'カ', 'サ', 'タ', 'ナ',
    'ハ', 'マ', 'ヤ', 'ラ', 'ワ', '漢字',
  ];

  List<SearchedLocation> _searchableLocations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLocations();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// 検索可能な地点を読み込む
  Future<void> _loadLocations() async {
    final locations = await LocationService.instance.getSearchableLocations();
    setState(() {
      _searchableLocations = locations;
      _isLoading = false;
    });
  }

  /// 検索フィールドの変更を監視
  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text;
    });
  }

  /// フィルタリングされた地点リストを取得
  List<SearchedLocation> get _filteredLocations {
    var filtered = _searchableLocations;

    // 検索クエリでフィルタリング
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = filtered.where((location) {
        return location.name.toLowerCase().contains(query) ||
            location.countryName.toLowerCase().contains(query);
      }).toList();
    }

    // あいうえおフィルター適用
    if (_selectedFilter != null) {
      if (_selectedFilter == '漢字') {
        // 漢字で始まる地点のみ
        filtered = filtered.where((location) {
          final firstChar = location.name[0];
          return _isKanji(firstChar);
        }).toList();
      } else {
        // カタカナフィルター
        filtered = filtered.where((location) {
          final firstChar = location.name[0];
          if (_isKatakana(firstChar)) {
            return _matchesKanaFilter(firstChar, _selectedFilter!);
          }
          return false;
        }).toList();
      }
    }

    return filtered;
  }

  /// 漢字判定
  bool _isKanji(String char) {
    final code = char.codeUnitAt(0);
    return (code >= 0x4E00 && code <= 0x9FFF) ||
        (code >= 0x3400 && code <= 0x4DBF);
  }

  /// カタカナ判定
  bool _isKatakana(String char) {
    final code = char.codeUnitAt(0);
    return code >= 0x30A0 && code <= 0x30FF;
  }

  /// カナフィルターにマッチするか判定
  bool _matchesKanaFilter(String char, String filter) {
    final kanaGroups = {
      'ア': ['ア', 'イ', 'ウ', 'エ', 'オ'],
      'カ': ['カ', 'キ', 'ク', 'ケ', 'コ', 'ガ', 'ギ', 'グ', 'ゲ', 'ゴ'],
      'サ': ['サ', 'シ', 'ス', 'セ', 'ソ', 'ザ', 'ジ', 'ズ', 'ゼ', 'ゾ'],
      'タ': ['タ', 'チ', 'ツ', 'テ', 'ト', 'ダ', 'ヂ', 'ヅ', 'デ', 'ド'],
      'ナ': ['ナ', 'ニ', 'ヌ', 'ネ', 'ノ'],
      'ハ': ['ハ', 'ヒ', 'フ', 'ヘ', 'ホ', 'バ', 'ビ', 'ブ', 'ベ', 'ボ', 'パ', 'ピ', 'プ', 'ペ', 'ポ'],
      'マ': ['マ', 'ミ', 'ム', 'メ', 'モ'],
      'ヤ': ['ヤ', 'ユ', 'ヨ'],
      'ラ': ['ラ', 'リ', 'ル', 'レ', 'ロ'],
      'ワ': ['ワ', 'ヲ', 'ン'],
    };

    return kanaGroups[filter]?.contains(char) ?? false;
  }

  /// 詳細画面へ遷移
  /*
  void _navigateToDetail(SearchedLocation location) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            CountryDetailScreen(countryCode: countryCode),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeInOut;

          var tween = Tween(begin: begin, end: end).chain(
            CurveTween(curve: curve),
          );

          return SlideTransition(
            position: animation.drive(tween),
            child: child,
          );
        },
      ),
    );
  }
  */


  /// 国別詳細画面へ遷移
  void _navigateToCountryDetail(String countryCode) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            CountryDetailScreen(countryCode: countryCode),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeInOut;

          var tween = Tween(begin: begin, end: end).chain(
            CurveTween(curve: curve),
          );

          return SlideTransition(
            position: animation.drive(tween),
            child: child,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.black : Colors.grey[100],
      appBar: AppBar(
        backgroundColor: isDark ? Colors.black : Colors.white,
        title: TextField(
          controller: _searchController,
          autofocus: false, // カーソルが自動で行かないように
          decoration: InputDecoration(
            hintText: '都市を検索...',
            border: InputBorder.none,
            hintStyle: TextStyle(
              color: isDark ? Colors.white70 : Colors.grey[600],
            ),
          ),
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black,
            fontSize: 18,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          // あいうえおフィルターボタン
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(8),
            child: Row(
              children: _kanaFilters.map((filter) {
                final isSelected = _selectedFilter == filter;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(filter),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedFilter = selected ? filter : null;
                      });
                    },
                    backgroundColor: isDark
                        ? const Color(0xFF1C1C1E)
                        : Colors.grey[300],
                    selectedColor: Colors.blue,
                    labelStyle: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : (isDark ? Colors.white70 : Colors.black87),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          // 地点リスト
          Expanded(
            child: _filteredLocations.isEmpty
                ? Center(
              child: Text(
                '該当する都市が見つかりません',
                style: TextStyle(
                  color: isDark ? Colors.white70 : Colors.grey[600],
                ),
              ),
            )
                : ListView.builder(
              itemCount: _filteredLocations.length,
              itemBuilder: (context, index) {
                final location = _filteredLocations[index];

                return ListTile(
                // 左側：国旗（タップで国別詳細画面へ）
                  leading: GestureDetector(
                    onTap: () => _navigateToCountryDetail(
                        location.countryCode),
                    child: SizedBox(
                      width: 40,
                      height: 40,
                      child: SvgPicture.asset(
                        'assets/images/flags/${location.countryCode}.svg',
                        fit: BoxFit.contain,
                        placeholderBuilder: (context) =>
                        const Icon(Icons.flag),
                      ),
                    ),
                  ),

                  title: Text(
                    location.name,
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                  subtitle: Text(
                    location.countryName,
                    style: TextStyle(
                      color: isDark
                          ? Colors.white70
                          : Colors.grey[600],
                    ),
                  ),
                  trailing: FavoriteButtonWidget(
                    locationId: location.id
                  ),
                  // trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () async {
                    final locationData = await LocationService.instance.getLocationData(location.id);
                    final favoriteData = FavoriteData.fromLocationDataObject(locationData);
                    Navigator.push(
                      context,
                      PageRouteBuilder(
                        pageBuilder: (context, animation, secondaryAnimation) =>
                            LocationDetailScreen(location: favoriteData),
                        transitionsBuilder: (context, animation,
                            secondaryAnimation, child) {
                          const begin = Offset(1.0, 0.0);
                          const end = Offset.zero;
                          const curve = Curves.easeInOut;

                          var tween = Tween(begin: begin, end: end).chain(
                            CurveTween(curve: curve),
                          );

                          return SlideTransition(
                            position: animation.drive(tween),
                            child: child,
                          );
                        },
                      ),
                    );
                   }
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}