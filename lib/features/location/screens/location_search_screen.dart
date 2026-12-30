import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:worldtime/features/location/models/searched_location.dart';
import 'package:worldtime/features/location/services/location_service.dart';
import 'package:worldtime/shared/services/speech_service.dart';
import 'package:worldtime/features/favorites/models/favorite_data.dart';
import 'package:worldtime/features/favorites/widgets/favorite_button_widget.dart';
import 'package:worldtime/core/utils/text_scale_utils.dart';
import 'package:worldtime/features/location/widgets/name_row_extents.dart';
import 'package:worldtime/features/location/widgets/search_field_decoration.dart';
import 'package:worldtime/features/location/widgets/section_index_bar.dart';
import 'package:worldtime/shared/utils/search_text_utils.dart';
import 'country_detail_screen.dart';
import 'location_detail_screen.dart';

/// 表示言語
enum DisplayLanguage { japanese, english }

class LocationSearchScreen extends StatefulWidget {
  const LocationSearchScreen({super.key});

  @override
  State<LocationSearchScreen> createState() => _LocationSearchScreenState();
}

class _LocationSearchScreenState extends State<LocationSearchScreen> {
  DisplayLanguage _displayLanguage = DisplayLanguage.japanese;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // 音声入力関連（シングルトンサービスを使用）
  final SpeechService _speechService = SpeechService.instance;
  bool _isListening = false;

  List<SearchedLocation> _searchableLocations = [];
  bool _isLoading = true;

  // オーバーレイ表示用の状態
  String? _currentSection;
  bool _isDragging = false;

  // 各行の高さ（スクロール計算とitemExtentBuilderで共有）。
  // 都市名が 1 行なら 96dp で、折り返す分だけ高くする
  final NameRowExtents _rowExtents = NameRowExtents(baseExtent: 96);
  List<double> _itemExtents = const [];

  // 日本語セクション（50音）
  static const List<String> _japaneseSections = [
    'ア',
    'イ',
    'ウ',
    'エ',
    'オ',
    'カ',
    'キ',
    'ク',
    'ケ',
    'コ',
    'サ',
    'シ',
    'ス',
    'セ',
    'ソ',
    'タ',
    'チ',
    'ツ',
    'テ',
    'ト',
    'ナ',
    'ニ',
    'ヌ',
    'ネ',
    'ノ',
    'ハ',
    'ヒ',
    'フ',
    'ヘ',
    'ホ',
    'マ',
    'ミ',
    'ム',
    'メ',
    'モ',
    'ヤ',
    'ユ',
    'ヨ',
    'ラ',
    'リ',
    'ル',
    'レ',
    'ロ',
    'ワ',
    'ヲ',
    'ン',
    '漢字',
  ];

  // 英語セクション
  static const List<String> _englishSections = [
    'A',
    'B',
    'C',
    'D',
    'E',
    'F',
    'G',
    'H',
    'I',
    'J',
    'K',
    'L',
    'M',
    'N',
    'O',
    'P',
    'Q',
    'R',
    'S',
    'T',
    'U',
    'V',
    'W',
    'X',
    'Y',
    'Z',
    '#',
  ];

  // ステータスストリームのサブスクリプション
  StreamSubscription<String>? _statusSubscription;

  @override
  void initState() {
    super.initState();
    debugPrint('LocationSearchScreen initState 開始');
    _loadLocations();
    _searchController.addListener(_onSearchChanged);
    _initSpeech();
  }

  /// 音声認識の初期化
  Future<void> _initSpeech() async {
    await _speechService.initialize();

    // 初期化完了前に画面が閉じられた場合は購読しない
    if (!mounted) return;

    // ステータス変更を購読
    _statusSubscription = _speechService.statusStream.listen((status) {
      debugPrint('LocationSearchScreen Speech status: $status');
      if (status == 'done' || status == 'notListening') {
        if (mounted) {
          setState(() {
            _isListening = false;
          });
        }
      }
    });

    if (mounted) {
      setState(() {});
    }
  }

  /// 音声入力を開始/停止
  void _toggleListening() async {
    if (_isListening) {
      await _speechService.stop();
      if (!mounted) return;
      setState(() {
        _isListening = false;
      });
    } else {
      if (_speechService.speechEnabled) {
        setState(() {
          _isListening = true;
        });
        // 選択中の表示言語に応じてロケールを設定
        final localeId = _displayLanguage == DisplayLanguage.japanese
            ? 'ja_JP'
            : 'en_US';
        await _speechService.listen(
          onResult: (result) {
            if (!mounted) return;
            final words = result.recognizedWords;
            setState(() {
              _searchController.text = words;
              _searchController.selection = TextSelection.fromPosition(
                TextPosition(offset: _searchController.text.length),
              );
            });
          },
          localeId: localeId,
          listenFor: const Duration(seconds: 30),
          pauseFor: const Duration(seconds: 3),
        );
      } else {
        // 音声認識が利用できない場合
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('音声認識が利用できません'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _statusSubscription?.cancel();
    if (_isListening) {
      _speechService.stop();
    }
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  /// 検索可能な地点を読み込む
  Future<void> _loadLocations() async {
    try {
      debugPrint('_loadLocations 開始 (isLoading: $_isLoading)');
      final locations = await LocationService.instance.getSearchableLocations();
      debugPrint('_loadLocations 取得完了: ${locations.length}件');
      if (!mounted) return;
      setState(() {
        _searchableLocations = locations;
        _isLoading = false;
      });
    } catch (e) {
      // エラーが発生してもローディング状態を解除
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    }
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

    // 検索クエリでフィルタリング（日本語・英語両対応）
    if (_searchQuery.isNotEmpty) {
      final query = normalizeForSearch(_searchQuery);
      filtered = filtered.where((location) {
        return normalizeForSearch(location.name).contains(query) ||
            normalizeForSearch(location.countryName).contains(query) ||
            normalizeForSearch(location.nameEn).contains(query) ||
            normalizeForSearch(location.countryNameEn).contains(query);
      }).toList();
    }

    return filtered;
  }

  /// ソート済み地点リストを取得
  List<SearchedLocation> get _sortedLocations {
    final locations = _filteredLocations.toList();

    if (_displayLanguage == DisplayLanguage.english) {
      // 英語モード: nameEnでアルファベット順にソート
      locations.sort((a, b) => a.nameEn.compareTo(b.nameEn));
    }
    // 日本語モード: JSONの順序を維持（pyucaソート済み）

    return locations;
  }

  /// ロケーションのセクションキーを取得
  String _getSectionKey(SearchedLocation location) {
    if (_displayLanguage == DisplayLanguage.japanese) {
      return _getJapaneseSectionKey(location.name);
    } else {
      return _getEnglishSectionKey(location.nameEn);
    }
  }

  /// 日本語セクションキーを取得
  String _getJapaneseSectionKey(String name) {
    if (name.isEmpty) return '他';
    final firstChar = name[0];
    final code = firstChar.codeUnitAt(0);

    // 漢字判定
    if ((code >= 0x4E00 && code <= 0x9FFF) ||
        (code >= 0x3400 && code <= 0x4DBF)) {
      return '漢字';
    }

    // カタカナ判定（50音すべてに対応）
    if (code >= 0x30A0 && code <= 0x30FF) {
      // 濁音・半濁音を清音に変換
      final kanaMap = {
        'ガ': 'カ',
        'ギ': 'キ',
        'グ': 'ク',
        'ゲ': 'ケ',
        'ゴ': 'コ',
        'ザ': 'サ',
        'ジ': 'シ',
        'ズ': 'ス',
        'ゼ': 'セ',
        'ゾ': 'ソ',
        'ダ': 'タ',
        'ヂ': 'チ',
        'ヅ': 'ツ',
        'デ': 'テ',
        'ド': 'ト',
        'バ': 'ハ',
        'ビ': 'ヒ',
        'ブ': 'フ',
        'ベ': 'ヘ',
        'ボ': 'ホ',
        'パ': 'ハ',
        'ピ': 'ヒ',
        'プ': 'フ',
        'ペ': 'ヘ',
        'ポ': 'ホ',
        'ァ': 'ア',
        'ィ': 'イ',
        'ゥ': 'ウ',
        'ェ': 'エ',
        'ォ': 'オ',
        'ャ': 'ヤ',
        'ュ': 'ユ',
        'ョ': 'ヨ',
        'ッ': 'ツ',
        'ー': 'ー',
        'ヮ': 'ワ',
      };

      final normalizedChar = kanaMap[firstChar] ?? firstChar;

      // 50音に含まれているか確認
      if (_japaneseSections.contains(normalizedChar)) {
        return normalizedChar;
      }
    }

    return '他';
  }

  /// 英語セクションキーを取得
  String _getEnglishSectionKey(String name) {
    if (name.isEmpty) return '#';

    // Unicode正規化: アクセント記号付き文字を基本文字に変換
    // Å -> A, É -> E など
    final normalized = name
        .replaceAll(RegExp(r'[ÀÁÂÃÄÅĀĂĄ]'), 'A')
        .replaceAll(RegExp(r'[ÈÉÊËĒĔĖĘĚ]'), 'E')
        .replaceAll(RegExp(r'[ÌÍÎÏĨĪĬĮ]'), 'I')
        .replaceAll(RegExp(r'[ÒÓÔÕÖØŌŎŐ]'), 'O')
        .replaceAll(RegExp(r'[ÙÚÛÜŨŪŬŮŰŲ]'), 'U')
        .replaceAll(RegExp(r'[ÇĆĈĊČ]'), 'C')
        .replaceAll(RegExp(r'[ÑŃŅŇŉ]'), 'N')
        .replaceAll(RegExp(r'[ŚŜŞŠ]'), 'S')
        .replaceAll(RegExp(r'[ŸÝ]'), 'Y')
        .replaceAll(RegExp(r'[ŹŻŽ]'), 'Z');

    final firstChar = normalized[0].toUpperCase();
    if (RegExp(r'[A-Z]').hasMatch(firstChar)) {
      return firstChar;
    }
    return '#';
  }

  /// セクションまでスクロール
  void _scrollToSection(String section) {
    if (!_scrollController.hasClients) return;

    // セクションに該当する最初のアイテムのインデックスを見つける
    final locations = _sortedLocations;
    int targetIndex = -1;

    for (int i = 0; i < locations.length; i++) {
      final locationSection = _getSectionKey(locations[i]);
      if (locationSection == section) {
        targetIndex = i;
        break;
      }
    }

    // 該当するセクションが見つかった場合、スクロール
    if (targetIndex >= 0) {
      final double targetOffset = _itemExtents
          .take(targetIndex)
          .fold(0.0, (sum, extent) => sum + extent);

      // スクロール可能な最大位置を超えないように調整
      final double maxScroll = _scrollController.position.maxScrollExtent;
      final double scrollTo = targetOffset < maxScroll
          ? targetOffset
          : maxScroll;

      _scrollController.animateTo(
        scrollTo,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  /// 各行の高さを、都市名の折り返しに合わせて求める
  List<double> _computeItemExtents(
    BuildContext context,
    List<SearchedLocation> locations,
    double listWidth,
  ) {
    final isJapanese = _displayLanguage == DisplayLanguage.japanese;
    // 国旗（40）とお気に入りボタン（48 + 右余白 24）、左右の余白と間隔（16×4）を
    // 除いた、都市名に使える幅
    final safeArea = MediaQuery.paddingOf(context);
    final nameWidth = listWidth - safeArea.horizontal - 40 - (48 + 24) - 16 * 4;
    return _rowExtents.compute(
      rows: [
        for (final location in locations)
          (title: isJapanese ? location.name : location.nameEn, secondary: ''),
      ],
      width: nameWidth,
      locale: Localizations.maybeLocaleOf(context),
      boldText: MediaQuery.boldTextOf(context),
      textScale: _nameTextScale(context),
      titleStyle: Theme.of(context).textTheme.bodyLarge!,
    );
  }

  /// 都市名の拡大率（表示側の clampedScaling と同じ上限）
  static const double _kNameMaxScale = 1.2;
  double _nameTextScale(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, _kNameMaxScale);

  /// セクションインデックスのドラッグ状態を更新
  void _updateDragState(String? section, bool isDragging) {
    setState(() {
      _currentSection = section;
      _isDragging = isDragging;
    });
  }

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

          var tween = Tween(
            begin: begin,
            end: end,
          ).chain(CurveTween(curve: curve));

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
    final sections = _displayLanguage == DisplayLanguage.japanese
        ? _japaneseSections
        : _englishSections;
    final locations = _sortedLocations;

    return Scaffold(
      backgroundColor: isDark ? Colors.black : Colors.grey[100],
      appBar: AppBar(
        backgroundColor: isDark ? Colors.black : Colors.white,
        title: TextScaleUtils.clampedScaling(
          maxScaleFactor: 1.3,
          child: TextField(
            controller: _searchController,
            autofocus: false,
            decoration: searchFieldDecoration(
              hintText: '都市を検索...',
              isDark: isDark,
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: Icon(
                        Icons.clear,
                        color: isDark ? Colors.white70 : Colors.grey[600],
                      ),
                      onPressed: () {
                        _searchController.clear();
                      },
                    )
                  : null,
            ),
            style: TextStyle(
              color: isDark ? Colors.white : Colors.black,
              fontSize: 18,
            ),
          ),
        ),
        actions: [
          // 音声入力ボタン
          GestureDetector(
            onTap: _toggleListening,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _isListening
                      ? Colors.red.withValues(alpha: 0.2)
                      : Colors.transparent,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _isListening ? Icons.mic : Icons.mic_none,
                  color: _isListening
                      ? Colors.red
                      : (isDark ? Colors.white70 : Colors.grey[600]),
                  size: 26,
                ),
              ),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // 言語切り替えボタン
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  color: isDark ? Colors.black : Colors.white,
                  child: Row(
                    children: [
                      Expanded(
                        child: _LanguageButton(
                          label: '🇯🇵 日本語',
                          isSelected:
                              _displayLanguage == DisplayLanguage.japanese,
                          onTap: () {
                            setState(() {
                              _displayLanguage = DisplayLanguage.japanese;
                            });
                          },
                          isDark: isDark,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _LanguageButton(
                          label: '🇺🇸 English',
                          isSelected:
                              _displayLanguage == DisplayLanguage.english,
                          onTap: () {
                            setState(() {
                              _displayLanguage = DisplayLanguage.english;
                            });
                          },
                          isDark: isDark,
                        ),
                      ),
                    ],
                  ),
                ),
                // 地点リスト + セクションインデックス
                Expanded(
                  child: locations.isEmpty
                      ? Center(
                          child: Text(
                            '該当する都市が見つかりません',
                            style: TextStyle(
                              color: isDark ? Colors.white70 : Colors.grey[600],
                            ),
                          ),
                        )
                      : Stack(
                          children: [
                            // メインリスト
                            LayoutBuilder(
                              builder: (context, constraints) {
                                _itemExtents = _computeItemExtents(
                                  context,
                                  locations,
                                  constraints.maxWidth,
                                );
                                return ListView.builder(
                                  controller: _scrollController,
                                  itemCount: locations.length,
                                  itemExtentBuilder: (index, _) =>
                                      index < _itemExtents.length
                                      ? _itemExtents[index]
                                      : null,
                                  itemBuilder: (context, index) {
                                    final location = locations[index];
                                    final displayName =
                                        _displayLanguage ==
                                            DisplayLanguage.japanese
                                        ? location.name
                                        : location.nameEn;
                                    final displayCountry =
                                        _displayLanguage ==
                                            DisplayLanguage.japanese
                                        ? location.countryName
                                        : location.countryNameEn;
                                    final secondaryName =
                                        _displayLanguage ==
                                            DisplayLanguage.japanese
                                        ? location.nameEn
                                        : location.name;

                                    return ListTile(
                                      isThreeLine: true,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 16,
                                          ),
                                      leading: GestureDetector(
                                        onTap: () => _navigateToCountryDetail(
                                          location.countryCode,
                                        ),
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
                                      title: TextScaleUtils.clampedScaling(
                                        maxScaleFactor: _kNameMaxScale,
                                        child: Text(
                                          displayName,
                                          style: TextStyle(
                                            color: isDark
                                                ? Colors.white
                                                : Colors.black,
                                          ),
                                        ),
                                      ),
                                      subtitle: TextScaleUtils.clampedScaling(
                                        maxScaleFactor: 1.0,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              secondaryName,
                                              style: TextStyle(
                                                color: isDark
                                                    ? Colors.white60
                                                    : Colors.grey[500],
                                                fontSize: 12,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            Text(
                                              displayCountry,
                                              style: TextStyle(
                                                color: isDark
                                                    ? Colors.white70
                                                    : Colors.grey[600],
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ),
                                      ),
                                      trailing: Container(
                                        margin: const EdgeInsets.only(
                                          right: 24,
                                        ),
                                        child: FavoriteButtonWidget(
                                          locationId: location.id,
                                        ),
                                      ),
                                      onTap: () async {
                                        final FavoriteData favoriteData;
                                        try {
                                          final locationData =
                                              await LocationService.instance
                                                  .getLocationData(location.id);
                                          favoriteData =
                                              FavoriteData.fromLocationDataObject(
                                                locationData,
                                              );
                                        } catch (e) {
                                          debugPrint(
                                            'Error loading location ${location.id}: $e',
                                          );
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  '地点データの読み込みに失敗しました',
                                                ),
                                              ),
                                            );
                                          }
                                          return;
                                        }
                                        if (!context.mounted) return;
                                        Navigator.push(
                                          context,
                                          PageRouteBuilder(
                                            pageBuilder:
                                                (
                                                  context,
                                                  animation,
                                                  secondaryAnimation,
                                                ) => LocationDetailScreen(
                                                  location: favoriteData,
                                                ),
                                            transitionsBuilder:
                                                (
                                                  context,
                                                  animation,
                                                  secondaryAnimation,
                                                  child,
                                                ) {
                                                  const begin = Offset(
                                                    1.0,
                                                    0.0,
                                                  );
                                                  const end = Offset.zero;
                                                  const curve =
                                                      Curves.easeInOut;
                                                  var tween =
                                                      Tween(
                                                        begin: begin,
                                                        end: end,
                                                      ).chain(
                                                        CurveTween(
                                                          curve: curve,
                                                        ),
                                                      );
                                                  return SlideTransition(
                                                    position: animation.drive(
                                                      tween,
                                                    ),
                                                    child: child,
                                                  );
                                                },
                                          ),
                                        );
                                      },
                                    );
                                  },
                                );
                              },
                            ),
                            // セクションインデックス（右端）
                            Positioned(
                              right: 0,
                              top: 0,
                              bottom: 0,
                              child: SectionIndexBar(
                                sections: sections,
                                onSectionTap: _scrollToSection,
                                onDragUpdate: _updateDragState,
                                isDark: isDark,
                              ),
                            ),
                            // オーバーレイインジケーター（画面中央）
                            if (_isDragging && _currentSection != null)
                              Positioned(
                                left: 0,
                                right: 0,
                                top: 0,
                                bottom: 0,
                                child: Center(
                                  child: Container(
                                    width: 80,
                                    height: 80,
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? Colors.blue[700]!.withValues(
                                              alpha: 0.9,
                                            )
                                          : Colors.blue[600]!.withValues(
                                              alpha: 0.9,
                                            ),
                                      borderRadius: BorderRadius.circular(12),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(
                                            alpha: 0.3,
                                          ),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Center(
                                      child: Text(
                                        _currentSection!,
                                        style: const TextStyle(
                                          fontSize: 40,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                ),
              ],
            ),
    );
  }
}

/// 言語切り替えボタン
class _LanguageButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isDark;

  const _LanguageButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.blue
              : (isDark ? const Color(0xFF1C1C1E) : Colors.grey[300]),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected
                  ? Colors.white
                  : (isDark ? Colors.white70 : Colors.black87),
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}
