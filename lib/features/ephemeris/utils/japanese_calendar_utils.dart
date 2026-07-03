// lib/features/ephemeris/utils/japanese_calendar_utils.dart
import 'dart:math';
import 'package:timezone/timezone.dart' as tz;
import 'lunar_calendar_utils.dart' as lunar;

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

/// 干支（日干支）データ
class EtoData {
  final int index; // 0-59
  final String kanshi; // 干支（例：甲子）
  final String kanshiReading; // 読み（例：きのえね）
  final String kan; // 十干
  final String shi; // 十二支

  const EtoData({
    required this.index,
    required this.kanshi,
    required this.kanshiReading,
    required this.kan,
    required this.shi,
  });
}

/// 十二直データ
class JunichokuData {
  final int index; // 0-11
  final String name; // 名称
  final String nameReading; // 読み
  final String fortune; // 吉凶
  final String description; // 説明

  const JunichokuData({
    required this.index,
    required this.name,
    required this.nameReading,
    required this.fortune,
    required this.description,
  });
}

/// 二十八宿データ
class NijuhashiShukuData {
  final int index; // 0-27
  final String name; // 名称
  final String nameReading; // 読み
  final String description; // 説明

  const NijuhashiShukuData({
    required this.index,
    required this.name,
    required this.nameReading,
    required this.description,
  });
}

/// 二十七宿データ
class NijushichiShukuData {
  final int index; // 0-26
  final String name; // 名称
  final String nameReading; // 読み
  final String description; // 説明

  const NijushichiShukuData({
    required this.index,
    required this.name,
    required this.nameReading,
    required this.description,
  });
}

/// 九星データ
class KyuseiData {
  final int index; // 0-8
  final String name; // 名称
  final String nameReading; // 読み

  const KyuseiData({
    required this.index,
    required this.name,
    required this.nameReading,
  });
}

/// 暦注データ
class RekichuData {
  final String name; // 名称
  final String nameReading; // 読み
  final String description; // 説明
  final bool isGood; // 吉日かどうか

  const RekichuData({
    required this.name,
    required this.nameReading,
    required this.description,
    required this.isGood,
  });
}

/// 旧暦日付情報（互換性のため）
class LunarDateInfo {
  final int month;
  final int day;
  final bool isLeapMonth;
  final String displayString;

  const LunarDateInfo({
    required this.month,
    required this.day,
    required this.isLeapMonth,
    required this.displayString,
  });
}

/// 日本の暦計算ユーティリティ
///
/// 通常の暦計算（干支、二十八宿など）は日付のみで計算可能。
/// 旧暦計算はLunarCalendarUtilsを使用（タイムゾーン考慮が必要）。
class JapaneseCalendarUtils {
  static const double _deg2rad = pi / 180.0;

  // ============================================================
  // 定数定義
  // ============================================================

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

  /// 十干の定義
  static const List<(String, String)> _jikkan = [
    ('甲', 'きのえ'),
    ('乙', 'きのと'),
    ('丙', 'ひのえ'),
    ('丁', 'ひのと'),
    ('戊', 'つちのえ'),
    ('己', 'つちのと'),
    ('庚', 'かのえ'),
    ('辛', 'かのと'),
    ('壬', 'みずのえ'),
    ('癸', 'みずのと'),
  ];

  /// 十二支の定義
  static const List<(String, String)> _junishi = [
    ('子', 'ね'),
    ('丑', 'うし'),
    ('寅', 'とら'),
    ('卯', 'う'),
    ('辰', 'たつ'),
    ('巳', 'み'),
    ('午', 'うま'),
    ('未', 'ひつじ'),
    ('申', 'さる'),
    ('酉', 'とり'),
    ('戌', 'いぬ'),
    ('亥', 'い'),
  ];

  /// 十二直の定義
  static const List<(String, String, String, String)> _junichoku = [
    ('建', 'たつ', '中吉', '万事に用いて吉。ただし動土は凶'),
    ('除', 'のぞく', '小吉', '掃除・治療吉。婚礼・旅行は凶'),
    ('満', 'みつ', '大吉', '万事に吉'),
    ('平', 'たいら', '大吉', '万事に吉'),
    ('定', 'さだん', '小吉', '建築・移転・婚礼吉。訴訟・旅行は凶'),
    ('執', 'とる', '小吉', '建築・種まき吉。金銭出入りは凶'),
    ('破', 'やぶる', '凶', '訴訟・出陣は吉。祝い事は凶'),
    ('危', 'あやぶ', '凶', '万事控えめに。高所作業は凶'),
    ('成', 'なる', '小吉', '新規事業・建築吉。訴訟は凶'),
    ('納', 'おさん', '小吉', '物品購入・新築吉。婚礼・見合いは凶'),
    ('開', 'ひらく', '大吉', '開店・移転吉。葬儀は凶'),
    ('閉', 'とづ', '凶', '金銭出入り・建墓吉。開店・棟上げは凶'),
  ];

  /// 二十八宿の定義
  static const List<(String, String, String)> _nijuhashiShuku = [
    ('角', 'かく', '衣類裁断・建築・結婚吉。葬式は凶'),
    ('亢', 'こう', '結納・衣類裁断吉。種まきは凶'),
    ('氐', 'てい', '結婚・開店・酒造り吉'),
    ('房', 'ぼう', '結婚・旅行・移転・開店・祭祀吉'),
    ('心', 'しん', '祭祀・移転・旅行吉。造作・葬式は凶'),
    ('尾', 'び', '結婚・開店・移転・造作・新規事業吉'),
    ('箕', 'き', '動土・池掘り・仕入れ・集金・改築吉。結婚・葬式は凶'),
    ('斗', 'と', '土掘り・開店・造作吉'),
    ('牛', 'ぎゅう', '移転・旅行・金談は凶'),
    ('女', 'じょ', '稽古始め・お披露目吉。訴訟・結婚・葬式は凶'),
    ('虚', 'きょ', '入学・家建築吉。相談事・造作は凶'),
    ('危', 'き', '壁塗り・船造り・酒作り吉。衣類裁断・高所作業は凶'),
    ('室', 'しつ', '結婚・祝い事・祭祀・井戸掘り吉'),
    ('壁', 'へき', '開店・旅行・結婚・衣類裁断・新規事業開始吉'),
    ('奎', 'けい', '家建築・文芸・樹木植替え吉'),
    ('婁', 'ろう', '婚礼・造作吉'),
    ('胃', 'い', '就職・婚礼・造作吉。衣類裁断は凶'),
    ('昴', 'ぼう', '神仏詣で・祝い事吉。衣類裁断・葬式は凶'),
    ('畢', 'ひつ', '祭祀・婚礼・棟上げ・新規取引開始吉'),
    ('觜', 'し', '稽古始め・運搬始め吉。造作は凶'),
    ('参', 'しん', '仕入れ・納入・取引開始・祝い事・縁談吉'),
    ('井', 'せい', '神仏詣で・種蒔き・動土・普請吉'),
    ('鬼', 'き', '万事に吉'),
    ('柳', 'りゅう', '物事を断る吉。婚礼・新規事業は凶'),
    ('星', 'せい', '乗馬始め・便所改造吉。婚礼・葬式は凶'),
    ('張', 'ちょう', '就職・見合い・神仏祈願・祝い事吉'),
    ('翼', 'よく', '耕作始め・種蒔き・出行・旅行吉'),
    ('軫', 'しん', '地鎮祭・棟上げ・井戸掘り・神仏祭祀・祝い事吉'),
  ];

  /// 二十七宿の定義
  static const List<(String, String, String)> _nijushichiShuku = [
    ('角', 'かく', '衣類裁断・柱立・普請造作・結婚は吉'),
    ('亢', 'こう', '衣類仕立・物品購入・種蒔きは吉'),
    ('氐', 'てい', '結婚・開店・結納・酒造りは吉'),
    ('房', 'ぼう', '結婚・旅行・移転・開店・祭祀は吉'),
    ('心', 'しん', '祭祀・移転・旅行は吉、造作・葬式は凶'),
    ('尾', 'び', '結婚・開店・移転・造作・新規事業は吉'),
    ('箕', 'き', '動土・池掘り・仕入れ・集金・改築は吉'),
    ('斗', 'と', '土掘り・開店・造作は吉'),
    ('女', 'じょ', '稽古始め・お披露目は吉'),
    ('虚', 'きょ', '入学・習い事始めは吉'),
    ('危', 'き', '壁塗り・船普請・酒作りは吉'),
    ('室', 'しつ', '結婚・祝い事・祭祀・井戸掘りは吉'),
    ('壁', 'へき', '開店・旅行・結婚・衣類裁断は吉'),
    ('奎', 'けい', '開店・文芸・樹木植え替えは吉'),
    ('婁', 'ろう', '婚礼・造作は大吉'),
    ('胃', 'い', '就職・婚礼・造作は吉'),
    ('昴', 'ぼう', '神仏詣で・祝い事は吉'),
    ('畢', 'ひつ', '祭祀・婚礼・棟上げ・新規取引開始は吉'),
    ('觜', 'し', '稽古始め・運搬始めは吉'),
    ('参', 'しん', '仕入れ・納入・取引開始・祝い事・縁談は吉'),
    ('井', 'せい', '神仏詣で・種蒔き・動土・普請は吉'),
    ('鬼', 'き', '万事に大吉'),
    ('柳', 'りゅう', '物事を断るに吉'),
    ('星', 'せい', '乗馬始め・便所改造は吉'),
    ('張', 'ちょう', '就職・見合い・神仏祈願・祝い事は吉'),
    ('翼', 'よく', '耕作始め・種蒔き・出行・旅行は吉'),
    ('軫', 'しん', '地鎮祭・棟上げ・井戸掘りは吉'),
  ];

  /// 九星の定義
  static const List<(String, String)> _kyusei = [
    ('一白水星', 'いっぱくすいせい'),
    ('二黒土星', 'じこくどせい'),
    ('三碧木星', 'さんぺきもくせい'),
    ('四緑木星', 'しろくもくせい'),
    ('五黄土星', 'ごおうどせい'),
    ('六白金星', 'ろっぱくきんせい'),
    ('七赤金星', 'しちせききんせい'),
    ('八白土星', 'はっぱくどせい'),
    ('九紫火星', 'きゅうしかせい'),
  ];

  // ============================================================
  // 旧暦関連（calculateLunarDatePreciseへの委譲）
  // ============================================================

  /// デフォルトタイムゾーン（日本）- 遅延初期化
  static tz.Location get _defaultLocation => tz.getLocation('Asia/Tokyo');

  /// 旧暦を計算
  static (int month, int day, bool isLeapMonth) calculateLunarDatePrecise(
      int year, int month, int day, {tz.Location? location}) {
    final loc = location ?? _defaultLocation;
    final dateTime = tz.TZDateTime(loc, year, month, day, 12);
    final lunar = calculateLunarDatePreciseFromTz(dateTime);
    return (lunar.month, lunar.day, lunar.isLeapMonth);
  }

  /// 旧暦の日付文字列を取得
  static String getLunarDateString(int year, int month, int day,
      {tz.Location? location}) {
    final loc = location ?? _defaultLocation;
    final dateTime = tz.TZDateTime(loc, year, month, day, 12);
    return calculateLunarDatePreciseFromTz(dateTime).displayString;
  }

  /// 旧暦の詳細情報を取得
  static LunarDateInfo getLunarDateInfo(int year, int month, int day,
      {tz.Location? location}) {
    final loc = location ?? _defaultLocation;
    final dateTime = tz.TZDateTime(loc, year, month, day, 12);
    final lunar = calculateLunarDatePreciseFromTz(dateTime);
    return LunarDateInfo(
      month: lunar.month,
      day: lunar.day,
      isLeapMonth: lunar.isLeapMonth,
      displayString: lunar.displayString,
    );
  }

  /// tz.TZDateTimeから旧暦を計算（新しいAPI）
  static lunar.LunarDate calculateLunarDatePreciseFromTz(tz.TZDateTime dateTime) {
    return lunar.calculateLunarDatePrecise(dateTime);
  }

  // ============================================================
  // 通常の暦計算（日付のみで計算可能）
  // ============================================================

  /// 六曜を計算（旧暦の月日から算出）
  static RokuyoData calculateRokuyo(int year, int month, int day,
      {tz.Location? location}) {
    final loc = location ?? _defaultLocation;
    final dateTime = tz.TZDateTime(loc, year, month, day, 12);
    final lunarDate = lunar.calculateLunarDatePrecise(dateTime);
    final index = (lunarDate.month + lunarDate.day - 2) % 6;
    final rokuyo = _rokuyo[index];

    return RokuyoData(
      index: index,
      name: rokuyo.$1,
      nameReading: rokuyo.$2,
      description: rokuyo.$3,
      fortune: rokuyo.$4,
    );
  }

  /// 日干支を計算
  static EtoData calculateEto(int year, int month, int day) {
    // 基準日: 2024年1月1日 = 甲子（きのえね）の日
    // ※1984年は甲子の「年」であって1984-01-01の日干支は甲午。日の基準には使えない
    // UTCで日付を構築することで、DSTのある地域でも日数差が正しく整数日になる
    final baseDate = DateTime.utc(2024, 1, 1);
    final targetDate = DateTime.utc(year, month, day);
    final daysDiff = targetDate.difference(baseDate).inDays;

    var index = daysDiff % 60;
    if (index < 0) index += 60;

    final kanIndex = index % 10;
    final shiIndex = index % 12;

    final kan = _jikkan[kanIndex];
    final shi = _junishi[shiIndex];

    return EtoData(
      index: index,
      kanshi: '${kan.$1}${shi.$1}',
      kanshiReading: '${kan.$2}${shi.$2}',
      kan: kan.$1,
      shi: shi.$1,
    );
  }

  /// 二十八宿を計算
  static NijuhashiShukuData calculateNijuhashiShuku(int year, int month, int day) {
    // 基準日: 2026年1月1日 = 井宿（21番目）
    // UTCで日付を構築することで、DSTのある地域でも日数差が正しく整数日になる
    final baseDate = DateTime.utc(2026, 1, 1);
    final targetDate = DateTime.utc(year, month, day);
    final daysDiff = targetDate.difference(baseDate).inDays;

    var index = (daysDiff + 21) % 28;
    if (index < 0) index += 28;

    final shuku = _nijuhashiShuku[index];

    return NijuhashiShukuData(
      index: index,
      name: shuku.$1,
      nameReading: shuku.$2,
      description: shuku.$3,
    );
  }

  /// 旧暦月ごとの二十七宿の開始宿（宿曜経による）
  /// 正月=室, 2月=奎, 3月=胃, 4月=畢, 5月=参, 6月=鬼,
  /// 7月=張, 8月=角, 9月=氐, 10月=心, 11月=斗, 12月=虚
  static const List<int> _nijushichiShukuMonthStart = [
    11, // 1月: 室
    13, // 2月: 奎
    15, // 3月: 胃
    17, // 4月: 畢
    19, // 5月: 参
    21, // 6月: 鬼
    24, // 7月: 張
    0, // 8月: 角
    2, // 9月: 氐
    4, // 10月: 心
    7, // 11月: 斗
    9, // 12月: 虚
  ];

  /// 二十七宿を計算
  ///
  /// 旧暦の各月1日に決まった宿から始まり、1日に1宿ずつ進む。
  /// 閏月は同じ月番号の平月と同じ開始宿を用いる。
  static NijushichiShukuData calculateNijushichiShuku(int year, int month, int day,
      {tz.Location? location}) {
    final loc = location ?? _defaultLocation;
    final dateTime = tz.TZDateTime(loc, year, month, day, 12);
    final lunarDate = lunar.calculateLunarDatePrecise(dateTime);
    final start = _nijushichiShukuMonthStart[(lunarDate.month - 1) % 12];
    var index = (start + lunarDate.day - 1) % 27;
    if (index < 0) index += 27;

    final shuku = _nijushichiShuku[index];

    return NijushichiShukuData(
      index: index,
      name: shuku.$1,
      nameReading: shuku.$2,
      description: shuku.$3,
    );
  }

  /// 指定年の冬至（黄経270°）または夏至（黄経90°）の日付を探す
  static DateTime _findSolsticeDate(int year, {required bool winter}) {
    final startDay =
        winter ? DateTime.utc(year, 12, 17) : DateTime.utc(year, 6, 17);
    for (var i = 0; i < 10; i++) {
      final d = startDay.add(Duration(days: i));
      final long = calculateSolarLongitude(d.year, d.month, d.day);
      final crossed = winter
          ? (long >= 270 || long < 90) // 270°を越えた（年末は345°未満に収まる）
          : (long >= 90 && long < 270);
      if (crossed) return d;
    }
    // 見つからない場合は概算日（通常到達しない）
    return winter ? DateTime.utc(year, 12, 22) : DateTime.utc(year, 6, 21);
  }

  /// 指定日（UTC日付）に最も近い甲子の日を返す
  /// ちょうど30日で等距離の場合は前の甲子日を採用する
  static DateTime _nearestKoshiDay(DateTime dateUtc) {
    // 2024年1月1日 = 甲子（calculateEtoと同じ基準日）
    final base = DateTime.utc(2024, 1, 1);
    var diff = dateUtc.difference(base).inDays % 60;
    if (diff < 0) diff += 60;
    return diff <= 30
        ? dateUtc.subtract(Duration(days: diff))
        : dateUtc.add(Duration(days: 60 - diff));
  }

  /// 日家九星を計算
  ///
  /// 冬至に最も近い甲子日から陽遁（一白から昇順）、
  /// 夏至に最も近い甲子日から陰遁（九紫から降順）で切り替わる。
  /// ※ 遁始めが等距離になる年の閏遁の扱いは流派により異なるため、
  ///   ここでは「前の甲子日」を採用する簡便法とする
  static KyuseiData calculateKyusei(int year, int month, int day) {
    final targetDate = DateTime.utc(year, month, day);

    // 対象日以前で最新の遁始め（冬至/夏至に最も近い甲子日）を探す
    // 遁始めの間隔は最長でも約210日のため、前年までの候補で必ず見つかる
    DateTime? tonStart;
    var isYoton = true;
    for (final (y, winter) in [
      (year, true),
      (year, false),
      (year - 1, true),
      (year - 1, false),
    ]) {
      final solstice = _findSolsticeDate(y, winter: winter);
      final start = _nearestKoshiDay(solstice);
      if (!start.isAfter(targetDate) &&
          (tonStart == null || start.isAfter(tonStart))) {
        tonStart = start;
        isYoton = winter;
      }
    }

    final daysSince = targetDate.difference(tonStart!).inDays;
    final index = isYoton
        ? daysSince % 9 // 陽遁: 一白(0)から昇順
        : ((8 - daysSince) % 9 + 9) % 9; // 陰遁: 九紫(8)から降順

    final kyusei = _kyusei[index];

    return KyuseiData(
      index: index,
      name: kyusei.$1,
      nameReading: kyusei.$2,
    );
  }

  /// 十二直を計算
  static JunichokuData calculateJunichoku(int year, int month, int day) {
    final eto = calculateEto(year, month, day);
    final shiIndex = _junishi.indexWhere((e) => e.$1 == eto.shi);

    final solarTerm = getCurrentSolarTerm(year, month, day);
    var setsugetsuIndex = (solarTerm.index - 21 + 24) % 24;
    final monthIndex = setsugetsuIndex ~/ 2;

    final kenShiIndex = (monthIndex + 2) % 12;
    var junichokuIndex = (shiIndex - kenShiIndex + 12) % 12;

    final junichoku = _junichoku[junichokuIndex];

    return JunichokuData(
      index: junichokuIndex,
      name: junichoku.$1,
      nameReading: junichoku.$2,
      fortune: junichoku.$3,
      description: junichoku.$4,
    );
  }

  // ============================================================
  // 太陽黄経・二十四節気
  // ============================================================

  /// 太陽黄経を計算（度）
  static double calculateSolarLongitude(int year, int month, int day) {
    final date = DateTime(year, month, day, 12); // 正午
    final jd = _toJulianDate(date);
    return _longitudeOfSun(_toJulianCentury(jd));
  }

  /// 現在の二十四節気を取得（直前の節気）
  static SolarTermData getCurrentSolarTerm(int year, int month, int day) {
    final solarLong = calculateSolarLongitude(year, month, day);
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

  /// 指定日の二十四節気を取得（該当日なら返す、なければnull）
  static SolarTermData? getSolarTermForDate(int year, int month, int day) {
    final solarLong = calculateSolarLongitude(year, month, day);
    final prevDate = DateTime(year, month, day).subtract(const Duration(days: 1));
    final prevSolarLong =
        calculateSolarLongitude(prevDate.year, prevDate.month, prevDate.day);

    for (var i = 0; i < 24; i++) {
      final targetLong = (i * 15.0) % 360;

      bool crossed;
      if (targetLong == 0) {
        crossed = prevSolarLong > 345 && solarLong < 15;
      } else {
        crossed = prevSolarLong < targetLong && solarLong >= targetLong;
      }

      if (crossed) {
        final term = _solarTerms[i];
        return SolarTermData(
          index: i,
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

  /// 次の二十四節気を取得
  static (SolarTermData, DateTime) getNextSolarTerm(int year, int month, int day) {
    final solarLong = calculateSolarLongitude(year, month, day);

    final currentIndex = (solarLong / 15).floor();
    final nextIndex = (currentIndex + 1) % 24;
    final nextLong = nextIndex * 15.0;

    var searchDate = DateTime(year, month, day);
    for (var i = 0; i < 20; i++) {
      searchDate = searchDate.add(const Duration(days: 1));
      final searchLong = calculateSolarLongitude(
          searchDate.year, searchDate.month, searchDate.day);

      bool crossed;
      if (nextLong == 0) {
        // 春分（0°）越えは、黄経が345°以上から15°未満へ折り返したかで判定
        // （出発日の黄経がすでに345°超であることを理由に判定しない）
        crossed = searchLong >= 0 && searchLong < 15;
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

  /// 今後の二十四節気リストを取得
  static List<(SolarTermData, DateTime)> getUpcomingSolarTerms(
      int year, int month, int day, int count) {
    final terms = <(SolarTermData, DateTime)>[];
    var searchDate = DateTime(year, month, day);

    for (var i = 0; i < count && i < 24; i++) {
      final (term, termDate) = getNextSolarTerm(
          searchDate.year, searchDate.month, searchDate.day);
      terms.add((term, termDate));
      searchDate = termDate.add(const Duration(days: 1));
    }

    return terms;
  }

  /// 現在の七十二候を取得
  static SeasonData getCurrentSeason72(int year, int month, int day) {
    final solarLong = calculateSolarLongitude(year, month, day);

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

  // ============================================================
  // 暦注（選日）
  // ============================================================

  /// 暦注を計算
  static List<RekichuData> calculateRekichu(int year, int month, int day) {
    final rekichu = <RekichuData>[];

    if (_isFujojuNichi(year, month, day)) {
      rekichu.add(const RekichuData(
        name: '不成就日',
        nameReading: 'ふじょうじゅにち',
        description: '凶日。ことに事業開始等大凶',
        isGood: false,
      ));
    }

    if (_isJippogure(year, month, day)) {
      rekichu.add(const RekichuData(
        name: '十方暮',
        nameReading: 'じっぽうぐれ',
        description: '万事うまくいかない日',
        isGood: false,
      ));
    }

    if (_isTenshaichi(year, month, day)) {
      rekichu.add(const RekichuData(
        name: '天赦日',
        nameReading: 'てんしゃにち',
        description: '最上の大吉日。万事に吉',
        isGood: true,
      ));
    }

    if (_isIchiryuManbaibi(year, month, day)) {
      rekichu.add(const RekichuData(
        name: '一粒万倍日',
        nameReading: 'いちりゅうまんばいび',
        description: '種蒔き・事始めに吉。借金は凶',
        isGood: true,
      ));
    }

    final eto = calculateEto(year, month, day);
    if (eto.shi == '寅') {
      rekichu.add(const RekichuData(
        name: '寅の日',
        nameReading: 'とらのひ',
        description: '金運招来、旅行の出発に吉',
        isGood: true,
      ));
    }

    if (eto.shi == '巳') {
      rekichu.add(const RekichuData(
        name: '巳の日',
        nameReading: 'みのひ',
        description: '弁財天の縁日、金運に吉',
        isGood: true,
      ));
    }

    if (eto.kanshi == '庚申') {
      rekichu.add(const RekichuData(
        name: '庚申',
        nameReading: 'こうしん',
        description: '帝釈天・青面金剛の縁日',
        isGood: true,
      ));
    }

    if (eto.kanshi == '甲子') {
      rekichu.add(const RekichuData(
        name: '甲子',
        nameReading: 'きのえね',
        description: '大黒天の縁日、物事始めに最良',
        isGood: true,
      ));
    }

    return rekichu;
  }

  /// 指定日の暦データをまとめて取得
  static Map<String, dynamic> getCalendarDataForDate(int year, int month, int day) {
    return {
      'rokuyo': calculateRokuyo(year, month, day),
      'eto': calculateEto(year, month, day),
      'junichoku': calculateJunichoku(year, month, day),
      'nijuhashiShuku': calculateNijuhashiShuku(year, month, day),
      'nijushichiShuku': calculateNijushichiShuku(year, month, day),
      'kyusei': calculateKyusei(year, month, day),
      'solarTerm': getSolarTermForDate(year, month, day),
      'currentSolarTerm': getCurrentSolarTerm(year, month, day),
      'season72': getCurrentSeason72(year, month, day),
      'rekichu': calculateRekichu(year, month, day),
      'lunarDate': getLunarDateString(year, month, day),
    };
  }

  // ============================================================
  // 内部ヘルパー
  // ============================================================

  static bool _isFujojuNichi(int year, int month, int day) {
    final solarTerm = getCurrentSolarTerm(year, month, day);
    var setsugetsuIndex = (solarTerm.index - 21 + 24) % 24;
    final monthIndex = setsugetsuIndex ~/ 2;

    final startDays = [3, 4, 5, 6, 1, 2, 3, 4, 5, 6, 1, 2];
    final startDay = startDays[monthIndex];

    final pattern = [startDay, startDay + 8, startDay + 16, startDay + 24];
    return pattern.contains(day);
  }

  static bool _isJippogure(int year, int month, int day) {
    final eto = calculateEto(year, month, day);
    final index = eto.index;
    return (index >= 20 && index <= 29) || (index >= 50 && index <= 59);
  }

  static bool _isTenshaichi(int year, int month, int day) {
    final solarTerm = getCurrentSolarTerm(year, month, day);
    final eto = calculateEto(year, month, day);
    final seasonIndex = solarTerm.index;

    String? targetKanshi;
    if (seasonIndex >= 21 || seasonIndex < 3) {
      targetKanshi = '戊寅';
    } else if (seasonIndex >= 3 && seasonIndex < 9) {
      targetKanshi = '甲午';
    } else if (seasonIndex >= 9 && seasonIndex < 15) {
      targetKanshi = '戊申';
    } else {
      targetKanshi = '甲子';
    }

    return eto.kanshi == targetKanshi;
  }

  static bool _isIchiryuManbaibi(int year, int month, int day) {
    final solarTerm = getCurrentSolarTerm(year, month, day);
    final eto = calculateEto(year, month, day);

    var setsugetsuIndex = (solarTerm.index - 21 + 24) % 24;
    final monthIndex = (setsugetsuIndex ~/ 2) + 1;

    final patterns = {
      1: ['丑', '午'],
      2: ['酉', '寅'],
      3: ['子', '卯'],
      4: ['卯', '辰'],
      5: ['巳', '午'],
      6: ['酉', '午'],
      7: ['子', '未'],
      8: ['卯', '申'],
      9: ['酉', '午'],
      10: ['酉', '戌'],
      11: ['亥', '子'],
      12: ['卯', '子'],
    };

    return patterns[monthIndex]?.contains(eto.shi) ?? false;
  }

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

  static double _toJulianCentury(double jd) {
    return (jd - 2451545.0) / 36525.0;
  }

  static double _longitudeOfSun(double t) {
    double th = 0.0;
    double ang;

    final perturbations = [
      [31557.0, 161.0, 0.0004],
      [29930.0, 48.0, 0.0004],
      [2281.0, 221.0, 0.0005],
      [155.0, 118.0, 0.0005],
      [33718.0, 316.0, 0.0006],
      [9038.0, 64.0, 0.0007],
      [3035.0, 110.0, 0.0007],
      [65929.0, 45.0, 0.0007],
      [22519.0, 352.0, 0.0013],
      [45038.0, 254.0, 0.0015],
      [445267.0, 208.0, 0.0018],
      [19.0, 159.0, 0.0018],
      [32964.0, 158.0, 0.0020],
      [71998.1, 265.1, 0.0200],
    ];

    for (final entry in perturbations) {
      ang = (entry[0] * t + entry[1]) % 360.0;
      th += entry[2] * cos(_deg2rad * ang);
    }

    ang = (36000.7695 * t) % 360.0;
    ang = (ang + 280.4659) % 360.0;
    th = (th + ang) % 360.0;

    th += (0.0048 * t -
        0.0004 * cos(_deg2rad * ((35999.04 * t + 267.52) % 360.0)) -
        0.0004 * cos(_deg2rad * ((24381.68 * t + 132.87) % 360.0)));

    th += 1.9147 * cos(_deg2rad * ((35999.04 * t + 267.52) % 360.0));

    th = th % 360.0;
    if (th < 0) th += 360.0;

    return th;
  }
}
