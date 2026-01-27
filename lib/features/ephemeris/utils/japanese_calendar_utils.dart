// lib/features/ephemeris/utils/japanese_calendar_utils.dart
import 'dart:math';

/// 二十四節気データ
class SolarTermData {
  final int index; // 0-23
  final String name; // 節気名
  final String nameReading; // 読み
  final String nameEn; // 英語名
  final double longitude; // 太陽黄経
  final String description; // 説明

  const SolarTermData({
    required this.index,
    required this.name,
    required this.nameReading,
    required this.nameEn,
    required this.longitude,
    required this.description,
  });
}

/// 七十二候データ
class SeasonData {
  final int index; // 0-71
  final String name; // 候名
  final String nameReading; // 読み
  final String description; // 説明
  final int solarTermIndex; // 所属する節気のインデックス

  const SeasonData({
    required this.index,
    required this.name,
    required this.nameReading,
    required this.description,
    required this.solarTermIndex,
  });
}

/// 六曜データ
class RokuyoData {
  final int index; // 0-5
  final String name; // 名称
  final String nameReading; // 読み
  final String description; // 説明
  final String fortune; // 吉凶

  const RokuyoData({
    required this.index,
    required this.name,
    required this.nameReading,
    required this.description,
    required this.fortune,
  });
}

/// 日本の暦計算ユーティリティ
class JapaneseCalendarUtils {
  static const double _deg2rad = pi / 180.0;
  static const double _rad2deg = 180.0 / pi;

  /// 二十四節気の定義（太陽黄経0°から15°刻み）
  static const List<(String, String, String, String)> _solarTerms = [
    ('春分', 'しゅんぶん', 'Vernal Equinox', '昼と夜の長さがほぼ等しくなる'),
    ('清明', 'せいめい', 'Clear and Bright', '万物が清らかで明るくなる'),
    ('穀雨', 'こくう', 'Grain Rain', '穀物を潤す春の雨が降る'),
    ('立夏', 'りっか', 'Start of Summer', '夏の気配が立ち始める'),
    ('小満', 'しょうまん', 'Lesser Fullness', '万物が次第に成長して満ちる'),
    ('芒種', 'ぼうしゅ', 'Grain in Ear', '稲などの穀物の種をまく'),
    ('夏至', 'げし', 'Summer Solstice', '一年で最も昼が長い'),
    ('小暑', 'しょうしょ', 'Lesser Heat', '本格的な暑さが始まる'),
    ('大暑', 'たいしょ', 'Greater Heat', '一年で最も暑い時期'),
    ('立秋', 'りっしゅう', 'Start of Autumn', '秋の気配が立ち始める'),
    ('処暑', 'しょしょ', 'End of Heat', '暑さがおさまり始める'),
    ('白露', 'はくろ', 'White Dew', '草花に白い露がつく'),
    ('秋分', 'しゅうぶん', 'Autumnal Equinox', '昼と夜の長さがほぼ等しくなる'),
    ('寒露', 'かんろ', 'Cold Dew', '露が冷たく感じられる'),
    ('霜降', 'そうこう', 'Frost Descent', '霜が降り始める'),
    ('立冬', 'りっとう', 'Start of Winter', '冬の気配が立ち始める'),
    ('小雪', 'しょうせつ', 'Lesser Snow', '雪が降り始める'),
    ('大雪', 'たいせつ', 'Greater Snow', '本格的に雪が降る'),
    ('冬至', 'とうじ', 'Winter Solstice', '一年で最も昼が短い'),
    ('小寒', 'しょうかん', 'Lesser Cold', '寒さが厳しくなり始める'),
    ('大寒', 'だいかん', 'Greater Cold', '一年で最も寒い時期'),
    ('立春', 'りっしゅん', 'Start of Spring', '春の気配が立ち始める'),
    ('雨水', 'うすい', 'Rain Water', '雪が雨に変わり始める'),
    ('啓蟄', 'けいちつ', 'Awakening of Insects', '冬眠していた虫が動き出す'),
  ];

  /// 七十二候の定義
  static const List<(String, String, String)> _seasons72 = [
    // 春分（0）
    ('雀始巣', 'すずめはじめてすくう', '雀が巣を作り始める'),
    ('桜始開', 'さくらはじめてひらく', '桜の花が咲き始める'),
    ('雷乃発声', 'かみなりすなわちこえをはっす', '春の雷が鳴り始める'),
    // 清明（1）
    ('玄鳥至', 'つばめきたる', '燕が南からやってくる'),
    ('鴻雁北', 'こうがんかえる', '雁が北へ渡っていく'),
    ('虹始見', 'にじはじめてあらわる', '虹が見られるようになる'),
    // 穀雨（2）
    ('葭始生', 'あしはじめてしょうず', '葦が芽を出し始める'),
    ('霜止出苗', 'しもやみてなえいづる', '霜がやみ苗が育つ'),
    ('牡丹華', 'ぼたんはなさく', '牡丹の花が咲く'),
    // 立夏（3）
    ('蛙始鳴', 'かわずはじめてなく', '蛙が鳴き始める'),
    ('蚯蚓出', 'みみずいづる', 'ミミズが地上に出てくる'),
    ('竹笋生', 'たけのこしょうず', '筍が生えてくる'),
    // 小満（4）
    ('蚕起食桑', 'かいこおきてくわをはむ', '蚕が桑を盛んに食べ始める'),
    ('紅花栄', 'べにばなさかう', '紅花が盛んに咲く'),
    ('麦秋至', 'むぎのときいたる', '麦が熟し収穫期を迎える'),
    // 芒種（5）
    ('螳螂生', 'かまきりしょうず', 'カマキリが生まれる'),
    ('腐草為蛍', 'くされたるくさほたるとなる', '蛍が飛び交う'),
    ('梅子黄', 'うめのみきばむ', '梅の実が黄色く熟す'),
    // 夏至（6）
    ('乃東枯', 'なつかれくさかるる', '夏枯草が枯れる'),
    ('菖蒲華', 'あやめはなさく', 'あやめの花が咲く'),
    ('半夏生', 'はんげしょうず', '半夏が生える'),
    // 小暑（7）
    ('温風至', 'あつかぜいたる', '温かい風が吹く'),
    ('蓮始開', 'はすはじめてひらく', '蓮の花が咲き始める'),
    ('鷹乃学習', 'たかすなわちわざをならう', '鷹の幼鳥が飛ぶことを覚える'),
    // 大暑（8）
    ('桐始結花', 'きりはじめてはなをむすぶ', '桐の花が咲き始める'),
    ('土潤溽暑', 'つちうるおうてむしあつし', '土が湿り蒸し暑くなる'),
    ('大雨時行', 'たいうときどきふる', '大雨が時々降る'),
    // 立秋（9）
    ('涼風至', 'すずかぜいたる', '涼しい風が吹き始める'),
    ('寒蝉鳴', 'ひぐらしなく', 'ヒグラシが鳴く'),
    ('蒙霧升降', 'ふかききりまとう', '深い霧が立ち込める'),
    // 処暑（10）
    ('綿柎開', 'わたのはなしべひらく', '綿の花が咲く'),
    ('天地始粛', 'てんちはじめてさむし', '暑さがおさまり始める'),
    ('禾乃登', 'こくものすなわちみのる', '稲が実る'),
    // 白露（11）
    ('草露白', 'くさのつゆしろし', '草に降りた露が白く光る'),
    ('鶺鴒鳴', 'せきれいなく', 'セキレイが鳴く'),
    ('玄鳥去', 'つばめさる', '燕が南へ帰っていく'),
    // 秋分（12）
    ('雷乃収声', 'かみなりすなわちこえをおさむ', '雷が鳴らなくなる'),
    ('蟄虫坏戸', 'むしかくれてとをふさぐ', '虫が土中に隠れ穴をふさぐ'),
    ('水始涸', 'みずはじめてかるる', '田の水を抜き稲刈りに備える'),
    // 寒露（13）
    ('鴻雁来', 'こうがんきたる', '雁が渡ってくる'),
    ('菊花開', 'きくのはなひらく', '菊の花が咲く'),
    ('蟋蟀在戸', 'きりぎりすとにあり', 'キリギリスが戸口で鳴く'),
    // 霜降（14）
    ('霜始降', 'しもはじめてふる', '霜が降り始める'),
    ('霎時施', 'こさめときどきふる', '小雨がしとしと降る'),
    ('楓蔦黄', 'もみじつたきばむ', '紅葉や蔦が黄葉する'),
    // 立冬（15）
    ('山茶始開', 'つばきはじめてひらく', '山茶花が咲き始める'),
    ('地始凍', 'ちはじめてこおる', '大地が凍り始める'),
    ('金盞香', 'きんせんかさく', '水仙の花が咲く'),
    // 小雪（16）
    ('虹蔵不見', 'にじかくれてみえず', '虹を見かけなくなる'),
    ('朔風払葉', 'きたかぜこのはをはらう', '北風が木の葉を散らす'),
    ('橘始黄', 'たちばなはじめてきばむ', '橘の実が黄色くなる'),
    // 大雪（17）
    ('閉塞成冬', 'そらさむくふゆとなる', '天地の気が塞がれ冬となる'),
    ('熊蟄穴', 'くまあなにこもる', '熊が冬眠のため穴にこもる'),
    ('鱖魚群', 'さけのうおむらがる', '鮭が群がり川を上る'),
    // 冬至（18）
    ('乃東生', 'なつかれくさしょうず', '夏枯草が芽を出す'),
    ('麋角解', 'おおしかのつのおつる', '大鹿の角が落ちる'),
    ('雪下出麦', 'ゆきわたりてむぎいづる', '雪の下で麦が芽を出す'),
    // 小寒（19）
    ('芹乃栄', 'せりすなわちさかう', '芹がよく生育する'),
    ('水泉動', 'しみずあたたかをふくむ', '地中で凍った泉が動き始める'),
    ('雉始雊', 'きじはじめてなく', '雄の雉が鳴き始める'),
    // 大寒（20）
    ('款冬華', 'ふきのはなさく', '蕗の花が咲く'),
    ('水沢腹堅', 'さわみずこおりつめる', '沢の水が厚く凍る'),
    ('鶏始乳', 'にわとりはじめてとやにつく', '鶏が卵を産み始める'),
    // 立春（21）
    ('東風解凍', 'はるかぜこおりをとく', '東風が吹いて氷を解かす'),
    ('黄鶯睍睆', 'うぐいすなく', 'ウグイスが鳴き始める'),
    ('魚上氷', 'うおこおりをいづる', '割れた氷の間から魚が飛び出す'),
    // 雨水（22）
    ('土脉潤起', 'つちのしょううるおいおこる', '雨が降って土が湿り気を含む'),
    ('霞始靆', 'かすみはじめてたなびく', '霞がたなびき始める'),
    ('草木萌動', 'そうもくめばえいずる', '草木が芽吹き始める'),
    // 啓蟄（23）
    ('蟄虫啓戸', 'すごもりむしとをひらく', '冬眠していた虫が出てくる'),
    ('桃始笑', 'ももはじめてさく', '桃の花が咲き始める'),
    ('菜虫化蝶', 'なむしちょうとなる', '青虫が羽化して蝶になる'),
  ];

  /// 六曜の定義
  static const List<(String, String, String, String)> _rokuyo = [
    ('先勝', 'せんしょう', '午前中は吉、午後は凶', '急ぐことは吉'),
    ('友引', 'ともびき', '朝晩は吉、昼は凶', '友を引く、葬儀は避ける'),
    ('先負', 'せんぶ', '午前中は凶、午後は吉', '急がず控えめに'),
    ('仏滅', 'ぶつめつ', '一日中凶', '万事に凶'),
    ('大安', 'たいあん', '一日中吉', '万事に吉'),
    ('赤口', 'しゃっこう', '正午のみ吉', '火の元・刃物に注意'),
  ];

  /// 太陽黄経を計算（度）
  static double calculateSolarLongitude(DateTime date) {
    // ユリウス日を計算
    final jd = _toJulianDate(date);
    final t = (jd - 2451545.0) / 36525.0; // J2000.0からのユリウス世紀

    // 太陽の平均黄経
    final l0 = (280.46646 + 36000.76983 * t + 0.0003032 * t * t) % 360;

    // 太陽の平均近点角
    final m = (357.52911 + 35999.05029 * t - 0.0001537 * t * t) % 360;
    final mRad = m * _deg2rad;

    // 中心差
    final c = (1.914602 - 0.004817 * t - 0.000014 * t * t) * sin(mRad) +
        (0.019993 - 0.000101 * t) * sin(2 * mRad) +
        0.000289 * sin(3 * mRad);

    // 太陽の真黄経
    var sunLong = (l0 + c) % 360;
    if (sunLong < 0) sunLong += 360;

    return sunLong;
  }

  /// ユリウス日を計算
  static double _toJulianDate(DateTime date) {
    final utc = date.toUtc();
    final y = utc.year;
    final m = utc.month;
    final d = utc.day +
        (utc.hour + utc.minute / 60.0 + utc.second / 3600.0) / 24.0;

    final a = (14 - m) ~/ 12;
    final yy = y + 4800 - a;
    final mm = m + 12 * a - 3;

    return d +
        ((153 * mm + 2) ~/ 5) +
        365 * yy +
        (yy ~/ 4) -
        (yy ~/ 100) +
        (yy ~/ 400) -
        32045;
  }

  /// 指定日の二十四節気を取得（該当日なら返す、なければnull）
  static SolarTermData? getSolarTermForDate(DateTime date) {
    final solarLong = calculateSolarLongitude(date);
    final prevSolarLong = calculateSolarLongitude(
        date.subtract(const Duration(days: 1)));

    // 太陽黄経の15度ごとの境界をチェック
    for (var i = 0; i < 24; i++) {
      final targetLong = (i * 15.0) % 360;

      // 0度をまたぐ場合の処理
      bool crossed;
      if (targetLong == 0) {
        crossed = prevSolarLong > 345 && solarLong < 15;
      } else {
        crossed = prevSolarLong < targetLong && solarLong >= targetLong;
      }

      if (crossed) {
        final termIndex = i;
        final term = _solarTerms[termIndex];
        return SolarTermData(
          index: termIndex,
          name: term.$1,
          nameReading: term.$2,
          nameEn: term.$3,
          longitude: targetLong,
          description: term.$4,
        );
      }
    }
    return null;
  }

  /// 現在の二十四節気を取得（直前の節気）
  static SolarTermData getCurrentSolarTerm(DateTime date) {
    final solarLong = calculateSolarLongitude(date);

    // 太陽黄経から現在の節気インデックスを計算
    // 春分(0度)が0番目
    var index = (solarLong / 15).floor();
    if (index >= 24) index = 0;

    final term = _solarTerms[index];
    return SolarTermData(
      index: index,
      name: term.$1,
      nameReading: term.$2,
      nameEn: term.$3,
      longitude: index * 15.0,
      description: term.$4,
    );
  }

  /// 次の二十四節気を取得
  static (SolarTermData, DateTime) getNextSolarTerm(DateTime date) {
    final solarLong = calculateSolarLongitude(date);

    // 次の節気の黄経を計算
    final currentIndex = (solarLong / 15).floor();
    final nextIndex = (currentIndex + 1) % 24;
    final nextLong = nextIndex * 15.0;

    // 次の節気の日付を探索
    var searchDate = date;
    for (var i = 0; i < 20; i++) {
      searchDate = searchDate.add(const Duration(days: 1));
      final searchLong = calculateSolarLongitude(searchDate);

      bool crossed;
      if (nextLong == 0) {
        crossed = solarLong > 345 || searchLong >= 0 && searchLong < 15;
      } else {
        crossed = searchLong >= nextLong;
      }

      if (crossed) {
        final term = _solarTerms[nextIndex];
        return (
          SolarTermData(
            index: nextIndex,
            name: term.$1,
            nameReading: term.$2,
            nameEn: term.$3,
            longitude: nextLong,
            description: term.$4,
          ),
          searchDate
        );
      }
    }

    // フォールバック
    final term = _solarTerms[nextIndex];
    return (
      SolarTermData(
        index: nextIndex,
        name: term.$1,
        nameReading: term.$2,
        nameEn: term.$3,
        longitude: nextLong,
        description: term.$4,
      ),
      searchDate
    );
  }

  /// 現在の七十二候を取得
  static SeasonData getCurrentSeason72(DateTime date) {
    final solarLong = calculateSolarLongitude(date);

    // 太陽黄経から候のインデックスを計算（5度ごと）
    var index = (solarLong / 5).floor();
    if (index >= 72) index = 0;

    final season = _seasons72[index];
    return SeasonData(
      index: index,
      name: season.$1,
      nameReading: season.$2,
      description: season.$3,
      solarTermIndex: index ~/ 3,
    );
  }

  /// 六曜を計算
  static RokuyoData calculateRokuyo(DateTime date) {
    // 旧暦の月と日から計算
    // 簡易計算: (旧暦月 + 旧暦日) % 6
    // ここでは近似的な計算を使用
    final lunarDate = _approximateLunarDate(date);
    final lunarMonth = lunarDate.$1;
    final lunarDay = lunarDate.$2;

    final index = (lunarMonth + lunarDay - 1) % 6;
    final rokuyo = _rokuyo[index];

    return RokuyoData(
      index: index,
      name: rokuyo.$1,
      nameReading: rokuyo.$2,
      description: rokuyo.$3,
      fortune: rokuyo.$4,
    );
  }

  /// 旧暦の近似計算（月と日を返す）
  static (int, int) _approximateLunarDate(DateTime date) {
    // 基準日: 2000年1月6日 = 旧暦1999年12月1日（新月）
    const baseYear = 2000;
    const baseMonth = 1;
    const baseDay = 6;
    final baseDate = DateTime(baseYear, baseMonth, baseDay);

    // 朔望月
    const synodicMonth = 29.530588853;

    // 基準日からの日数
    final daysDiff = date.difference(baseDate).inDays;

    // 旧暦の月を計算
    final monthsSinceBase = daysDiff / synodicMonth;
    var lunarMonth = ((monthsSinceBase % 12) + 12).floor() % 12 + 1;

    // 旧暦の日を計算
    final daysInCurrentMonth = daysDiff % synodicMonth;
    var lunarDay = daysInCurrentMonth.floor() + 1;
    if (lunarDay > 30) lunarDay = 30;
    if (lunarDay < 1) lunarDay = 1;

    return (lunarMonth, lunarDay);
  }

  /// 今後の二十四節気リストを取得
  static List<(SolarTermData, DateTime)> getUpcomingSolarTerms(
      DateTime from, int count) {
    final terms = <(SolarTermData, DateTime)>[];
    var searchDate = from;

    for (var i = 0; i < count && i < 24; i++) {
      final (term, termDate) = getNextSolarTerm(searchDate);
      terms.add((term, termDate));
      searchDate = termDate.add(const Duration(days: 1));
    }

    return terms;
  }
}
