import 'dart:async';
import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:worldtime/shared/services/speech_service.dart';
import 'package:worldtime/core/utils/text_scale_utils.dart';
import 'package:worldtime/features/location/widgets/name_row_extents.dart';
import 'package:worldtime/features/location/widgets/search_field_decoration.dart';
import 'package:worldtime/features/location/widgets/section_index_bar.dart';
import 'package:worldtime/shared/utils/search_text_utils.dart';
import 'country_detail_screen.dart';

/// 表示言語
enum DisplayLanguage { japanese, english }

/// 国別検索画面
class CountryListScreen extends StatefulWidget {
  const CountryListScreen({super.key});

  @override
  State<CountryListScreen> createState() => _CountryListScreenState();
}

class _CountryListScreenState extends State<CountryListScreen> {
  DisplayLanguage _displayLanguage = DisplayLanguage.japanese;
  List<dynamic> _countries = [];
  List<dynamic> _filteredCountries = [];
  String _searchQuery = '';
  bool _isLoading = true;
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  // 音声入力関連（シングルトンサービスを使用）
  final SpeechService _speechService = SpeechService.instance;
  bool _isListening = false;

  // ステータスストリームのサブスクリプション
  StreamSubscription<String>? _statusSubscription;

  // オーバーレイ表示用の状態
  String? _currentSection;
  bool _isDragging = false;

  // 各行の高さ（スクロール計算とitemExtentBuilderで共有）。
  // 国名が 1 行なら 72dp で、折り返す分だけ高くする
  final NameRowExtents _rowExtents = NameRowExtents(baseExtent: 72);
  List<double> _itemExtents = const [];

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

  @override
  void initState() {
    super.initState();
    _loadCountries();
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
      debugPrint('CountryListScreen Speech status: $status');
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

  /// 検索フィールドの変更を監視
  void _onSearchChanged() {
    _filterCountries(_searchController.text);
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

  Future<void> _loadCountries() async {
    try {
      final String jsonString = await rootBundle.loadString(
        'assets/country/countries_list.json',
      );
      final List<dynamic> countries = json.decode(jsonString);
      if (!mounted) return;
      setState(() {
        _countries = countries;
        _filteredCountries = countries;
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

  void _filterCountries(String query) {
    setState(() {
      _searchQuery = normalizeForSearch(query);
      _filteredCountries = _countries.where((country) {
        final nameEn = normalizeForSearch(country['name_en'].toString());
        final nameJa = normalizeForSearch(country['name_ja'].toString());
        final code = normalizeForSearch(country['country_code'].toString());
        return nameEn.contains(_searchQuery) ||
            nameJa.contains(_searchQuery) ||
            code.contains(_searchQuery);
      }).toList();
    });
  }

  /// ソート済み国リストを取得
  List<dynamic> get _sortedCountries {
    final countries = _filteredCountries.toList();

    if (_displayLanguage == DisplayLanguage.english) {
      // 英語モード: name_enでアルファベット順にソート
      countries.sort(
        (a, b) => a['name_en'].toString().compareTo(b['name_en'].toString()),
      );
    }
    // 日本語モード: JSONの順序を維持（pyucaソート済み）

    return countries;
  }

  /// 国のセクションキーを取得
  String _getSectionKey(dynamic country) {
    if (_displayLanguage == DisplayLanguage.japanese) {
      return _getJapaneseSectionKey(country['name_ja'].toString());
    } else {
      return _getEnglishSectionKey(country['name_en'].toString());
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

    // カタカナ判定
    if (code >= 0x30A0 && code <= 0x30FF) {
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
        'ヮ': 'ワ',
      };

      final normalizedChar = kanaMap[firstChar] ?? firstChar;
      if (_japaneseSections.contains(normalizedChar)) {
        return normalizedChar;
      }
    }

    // ひらがな判定
    if (code >= 0x3040 && code <= 0x309F) {
      // ひらがなをカタカナに変換
      final katakanaCode = code + 0x60;
      final katakanaChar = String.fromCharCode(katakanaCode);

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
        'ヮ': 'ワ',
      };

      final normalizedChar = kanaMap[katakanaChar] ?? katakanaChar;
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

    final countries = _sortedCountries;
    int targetIndex = -1;

    for (int i = 0; i < countries.length; i++) {
      final countrySection = _getSectionKey(countries[i]);
      if (countrySection == section) {
        targetIndex = i;
        break;
      }
    }

    if (targetIndex >= 0) {
      final double targetOffset = _itemExtents
          .take(targetIndex)
          .fold(0.0, (sum, extent) => sum + extent);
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

  static const double _kRightPadding = SectionIndexBar.width + 4;

  /// 国名の拡大率の上限
  static const double _kNameMaxScale = 1.2;

  /// 各行の高さを、国名の折り返しに合わせて求める
  List<double> _computeItemExtents(
    BuildContext context,
    List<dynamic> countries,
    double listWidth,
  ) {
    final isJapanese = _displayLanguage == DisplayLanguage.japanese;
    final textTheme = Theme.of(context).textTheme;
    // 国旗（40）と左の余白・間隔（16×2）、右の余白を除いた、国名に使える幅
    final safeArea = MediaQuery.paddingOf(context);
    final nameWidth =
        listWidth - safeArea.horizontal - 40 - 16 * 2 - _kRightPadding;
    return _rowExtents.compute(
      rows: [
        for (final country in countries)
          (
            title: country[isJapanese ? 'name_ja' : 'name_en'].toString(),
            secondary: country[isJapanese ? 'name_en' : 'name_ja'].toString(),
          ),
      ],
      width: nameWidth,
      locale: Localizations.maybeLocaleOf(context),
      boldText: MediaQuery.boldTextOf(context),
      textScale: MediaQuery.textScalerOf(
        context,
      ).scale(1.0).clamp(1.0, _kNameMaxScale),
      titleStyle: textTheme.bodyLarge!,
      secondaryStyle: textTheme.bodyMedium!.copyWith(fontSize: 12),
    );
  }

  /// セクションインデックスのドラッグ状態を更新
  void _updateDragState(String? section, bool isDragging) {
    setState(() {
      _currentSection = section;
      _isDragging = isDragging;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sections = _displayLanguage == DisplayLanguage.japanese
        ? _japaneseSections
        : _englishSections;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: isDark ? Colors.black : Colors.grey[100],
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final countries = _sortedCountries;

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
              hintText: '国名・コードで検索',
              isDark: isDark,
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
      body: Column(
        children: [
          // 言語切り替えボタン
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: isDark ? Colors.black : Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: _LanguageButton(
                    label: '🇯🇵 日本語',
                    isSelected: _displayLanguage == DisplayLanguage.japanese,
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
                    isSelected: _displayLanguage == DisplayLanguage.english,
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
          // 国リスト + セクションインデックス
          Expanded(
            child: countries.isEmpty
                ? Center(
                    child: Text(
                      '該当する国が見つかりません',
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
                            countries,
                            constraints.maxWidth,
                          );
                          return ListView.builder(
                            controller: _scrollController,
                            itemCount: countries.length,
                            itemExtentBuilder: (index, _) =>
                                index < _itemExtents.length
                                ? _itemExtents[index]
                                : null,
                            itemBuilder: (context, index) {
                              final country = countries[index];
                              final displayName =
                                  _displayLanguage == DisplayLanguage.japanese
                                  ? country['name_ja']
                                  : country['name_en'];
                              final secondaryName =
                                  _displayLanguage == DisplayLanguage.japanese
                                  ? country['name_en']
                                  : country['name_ja'];

                              return ListTile(
                                // 右端の五十音バーの下に文字が入らないようにする
                                contentPadding: const EdgeInsets.only(
                                  left: 16,
                                  right: _kRightPadding,
                                ),
                                leading: SizedBox(
                                  width: 40,
                                  height: 40,
                                  child: SvgPicture.asset(
                                    'assets/images/flags/${country['country_code']}.svg',
                                    fit: BoxFit.contain,
                                    placeholderBuilder: (context) =>
                                        const Icon(Icons.flag),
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
                                subtitle: secondaryName.toString().isNotEmpty
                                    ? TextScaleUtils.clampedScaling(
                                        maxScaleFactor: _kNameMaxScale,
                                        child: Text(
                                          secondaryName,
                                          style: TextStyle(
                                            color: isDark
                                                ? Colors.white60
                                                : Colors.grey[500],
                                            fontSize: 12,
                                          ),
                                        ),
                                      )
                                    : null,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    PageRouteBuilder(
                                      pageBuilder:
                                          (
                                            context,
                                            animation,
                                            secondaryAnimation,
                                          ) => CountryDetailScreen(
                                            countryCode:
                                                country['country_code'],
                                          ),
                                      transitionsBuilder:
                                          (
                                            context,
                                            animation,
                                            secondaryAnimation,
                                            child,
                                          ) {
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
                                    ? Colors.blue[700]!.withOpacity(0.9)
                                    : Colors.blue[600]!.withOpacity(0.9),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.3),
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
