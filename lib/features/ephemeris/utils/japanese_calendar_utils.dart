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

/// 新月（朔）テーブルエントリ
class _NewMoonEntry {
  final int year; // 新暦年
  final int month; // 新暦月
  final int day; // 新暦日
  final int lunarMonth; // 旧暦月
  final bool isLeapMonth; // 閏月かどうか

  const _NewMoonEntry(
      this.year, this.month, this.day, this.lunarMonth, this.isLeapMonth);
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
    // 旧暦n月1日は (n-1) % 6 の六曜で始まる
    // 1月1日=先勝, 2月1日=友引, 3月1日=先負, 4月1日=仏滅, 5月1日=大安, 6月1日=赤口
    final lunarDate = _approximateLunarDate(date);
    final lunarMonth = lunarDate.$1;
    final lunarDay = lunarDate.$2;

    // (旧暦月 - 1 + 旧暦日 - 1) % 6 = (旧暦月 + 旧暦日 - 2) % 6
    final index = (lunarMonth + lunarDay - 2) % 6;
    final rokuyo = _rokuyo[index];

    return RokuyoData(
      index: index,
      name: rokuyo.$1,
      nameReading: rokuyo.$2,
      description: rokuyo.$3,
      fortune: rokuyo.$4,
    );
  }

  /// 旧暦の計算（月と日を返す）
  /// Jean Meeus のアルゴリズムを使用した精密計算 + 事前計算テーブルで補正
  static (int, int) _approximateLunarDate(DateTime date) {
    // 事前計算された朔日テーブルから検索
    final lunarData = _getLunarDateFromTable(date);
    if (lunarData != null) {
      return lunarData;
    }

    // テーブルにない場合は計算で求める
    return _calculateLunarDate(date);
  }

  /// 事前計算テーブルから旧暦を取得
  static (int, int)? _getLunarDateFromTable(DateTime date) {
    // 対象日のJST正午で計算
    final targetDate = DateTime(date.year, date.month, date.day, 12);

    // テーブルから該当する朔日を探す
    for (var i = 0; i < _newMoonTable.length - 1; i++) {
      final entry = _newMoonTable[i];
      final nextEntry = _newMoonTable[i + 1];

      final newMoonDate = DateTime(entry.year, entry.month, entry.day);
      final nextNewMoonDate =
          DateTime(nextEntry.year, nextEntry.month, nextEntry.day);

      if (targetDate.isAfter(newMoonDate.subtract(const Duration(hours: 12))) &&
          targetDate
              .isBefore(nextNewMoonDate.subtract(const Duration(hours: 12)))) {
        // この朔日から数えて何日目か
        final daysDiff = targetDate.difference(newMoonDate).inDays;
        final lunarDay = daysDiff + 1;

        return (entry.lunarMonth, lunarDay > 30 ? 30 : lunarDay);
      }
    }

    return null;
  }

  /// Jean Meeus アルゴリズムによる旧暦計算（フォールバック）
  static (int, int) _calculateLunarDate(DateTime date) {
    // 基準: 2000年1月6日 18:14 UTC = 新月 (Lunation 0)
    final j2000NewMoon = DateTime.utc(2000, 1, 6, 18, 14);
    const synodicMonth = 29.530588853;

    // JST に変換
    final jstDate = date.toUtc().add(const Duration(hours: 9));
    final daysDiff =
        jstDate.difference(j2000NewMoon).inHours / 24.0;

    // 何回目の朔望月か
    final lunationsSinceJ2000 = (daysDiff / synodicMonth).floor();

    // この朔日からの日数
    final daysIntoLunation =
        daysDiff - (lunationsSinceJ2000 * synodicMonth);
    var lunarDay = daysIntoLunation.floor() + 1;
    if (lunarDay > 30) lunarDay = 30;
    if (lunarDay < 1) lunarDay = 1;

    // 旧暦月の計算（中気による月名決定）
    // 2000年1月は旧暦11月（小寒〜立春の間）
    // 春分(0°)が1月、清明(15°)が2月...として計算
    final solarLong = calculateSolarLongitude(date);
    // 中気は30°ごと: 春分(0°)=1月の中気, 穀雨(30°)=2月の中気...
    // 旧暦月は中気の番号から決定
    var lunarMonth = ((solarLong / 30).floor() + 2) % 12;
    if (lunarMonth == 0) lunarMonth = 12;

    return (lunarMonth, lunarDay);
  }

  /// 新月（朔）テーブル: 新暦日付 → 旧暦月
  /// データは天文計算に基づく（JST）
  static const List<_NewMoonEntry> _newMoonTable = [
    // 2024年
    _NewMoonEntry(2024, 1, 11, 12, false), // 旧暦12月1日
    _NewMoonEntry(2024, 2, 10, 1, false), // 旧暦1月1日（旧正月）
    _NewMoonEntry(2024, 3, 10, 2, false), // 旧暦2月1日
    _NewMoonEntry(2024, 4, 9, 3, false), // 旧暦3月1日
    _NewMoonEntry(2024, 5, 8, 4, false), // 旧暦4月1日
    _NewMoonEntry(2024, 6, 6, 5, false), // 旧暦5月1日
    _NewMoonEntry(2024, 7, 6, 6, false), // 旧暦6月1日
    _NewMoonEntry(2024, 8, 4, 7, false), // 旧暦7月1日
    _NewMoonEntry(2024, 9, 3, 8, false), // 旧暦8月1日
    _NewMoonEntry(2024, 10, 3, 9, false), // 旧暦9月1日
    _NewMoonEntry(2024, 11, 1, 10, false), // 旧暦10月1日
    _NewMoonEntry(2024, 12, 1, 11, false), // 旧暦11月1日
    _NewMoonEntry(2024, 12, 31, 12, false), // 旧暦12月1日
    // 2025年
    _NewMoonEntry(2025, 1, 29, 1, false), // 旧暦1月1日（旧正月）
    _NewMoonEntry(2025, 2, 28, 2, false), // 旧暦2月1日
    _NewMoonEntry(2025, 3, 29, 3, false), // 旧暦3月1日
    _NewMoonEntry(2025, 4, 28, 4, false), // 旧暦4月1日
    _NewMoonEntry(2025, 5, 27, 5, false), // 旧暦5月1日
    _NewMoonEntry(2025, 6, 25, 6, false), // 旧暦閏6月1日（閏月）
    _NewMoonEntry(2025, 7, 25, 6, true), // 旧暦6月1日
    _NewMoonEntry(2025, 8, 23, 7, false), // 旧暦7月1日
    _NewMoonEntry(2025, 9, 22, 8, false), // 旧暦8月1日
    _NewMoonEntry(2025, 10, 21, 9, false), // 旧暦9月1日
    _NewMoonEntry(2025, 11, 20, 10, false), // 旧暦10月1日
    _NewMoonEntry(2025, 12, 20, 11, false), // 旧暦11月1日
    // 2026年
    _NewMoonEntry(2026, 1, 18, 12, false), // 旧暦12月1日
    _NewMoonEntry(2026, 2, 17, 1, false), // 旧暦1月1日（旧正月）
    _NewMoonEntry(2026, 3, 19, 2, false), // 旧暦2月1日
    _NewMoonEntry(2026, 4, 17, 3, false), // 旧暦3月1日
    _NewMoonEntry(2026, 5, 17, 4, false), // 旧暦4月1日
    _NewMoonEntry(2026, 6, 15, 5, false), // 旧暦5月1日
    _NewMoonEntry(2026, 7, 14, 6, false), // 旧暦6月1日
    _NewMoonEntry(2026, 8, 13, 7, false), // 旧暦7月1日
    _NewMoonEntry(2026, 9, 11, 8, false), // 旧暦8月1日
    _NewMoonEntry(2026, 10, 10, 9, false), // 旧暦9月1日
    _NewMoonEntry(2026, 11, 9, 10, false), // 旧暦10月1日
    _NewMoonEntry(2026, 12, 9, 11, false), // 旧暦11月1日
    // 2027年
    _NewMoonEntry(2027, 1, 7, 12, false), // 旧暦12月1日
    _NewMoonEntry(2027, 2, 6, 1, false), // 旧暦1月1日（旧正月）
    _NewMoonEntry(2027, 3, 8, 2, false), // 旧暦2月1日
    _NewMoonEntry(2027, 4, 6, 3, false), // 旧暦3月1日
    _NewMoonEntry(2027, 5, 6, 4, false), // 旧暦4月1日
    _NewMoonEntry(2027, 6, 4, 5, false), // 旧暦5月1日
    _NewMoonEntry(2027, 7, 4, 6, false), // 旧暦6月1日
    _NewMoonEntry(2027, 8, 2, 7, false), // 旧暦7月1日
    _NewMoonEntry(2027, 9, 1, 8, false), // 旧暦8月1日
    _NewMoonEntry(2027, 9, 30, 9, false), // 旧暦9月1日
    _NewMoonEntry(2027, 10, 30, 10, false), // 旧暦10月1日
    _NewMoonEntry(2027, 11, 28, 11, false), // 旧暦11月1日
    _NewMoonEntry(2027, 12, 28, 12, false), // 旧暦12月1日
    // 2028年
    _NewMoonEntry(2028, 1, 26, 1, false), // 旧暦1月1日（旧正月）
    _NewMoonEntry(2028, 2, 25, 2, false), // 旧暦2月1日
    _NewMoonEntry(2028, 3, 26, 3, false), // 旧暦3月1日
    _NewMoonEntry(2028, 4, 24, 4, false), // 旧暦4月1日
    _NewMoonEntry(2028, 5, 24, 5, false), // 旧暦5月1日
    _NewMoonEntry(2028, 6, 22, 6, false), // 旧暦6月1日
    _NewMoonEntry(2028, 7, 22, 7, false), // 旧暦7月1日
    _NewMoonEntry(2028, 8, 20, 8, false), // 旧暦8月1日
    _NewMoonEntry(2028, 9, 19, 9, false), // 旧暦9月1日
    _NewMoonEntry(2028, 10, 18, 10, false), // 旧暦10月1日
    _NewMoonEntry(2028, 11, 17, 11, false), // 旧暦11月1日
    _NewMoonEntry(2028, 12, 16, 12, false), // 旧暦12月1日
    // 2029年
    _NewMoonEntry(2029, 1, 14, 1, false), // 旧暦1月1日（旧正月）
    _NewMoonEntry(2029, 2, 13, 2, false), // 旧暦2月1日
    _NewMoonEntry(2029, 3, 15, 3, false), // 旧暦3月1日
    _NewMoonEntry(2029, 4, 13, 4, false), // 旧暦4月1日
    _NewMoonEntry(2029, 5, 13, 5, false), // 旧暦5月1日
    _NewMoonEntry(2029, 6, 12, 6, false), // 旧暦6月1日
    _NewMoonEntry(2029, 7, 11, 7, false), // 旧暦7月1日
    _NewMoonEntry(2029, 8, 10, 8, false), // 旧暦8月1日
    _NewMoonEntry(2029, 9, 8, 9, false), // 旧暦9月1日
    _NewMoonEntry(2029, 10, 8, 10, false), // 旧暦10月1日
    _NewMoonEntry(2029, 11, 6, 11, false), // 旧暦11月1日
    _NewMoonEntry(2029, 12, 6, 12, false), // 旧暦12月1日
    // 2030年
    _NewMoonEntry(2030, 1, 4, 1, false), // 旧暦1月1日（旧正月）
    _NewMoonEntry(2030, 2, 3, 2, false), // 旧暦2月1日
    _NewMoonEntry(2030, 3, 4, 3, false), // 旧暦3月1日
    _NewMoonEntry(2030, 4, 3, 4, false), // 旧暦4月1日
    _NewMoonEntry(2030, 5, 2, 5, false), // 旧暦5月1日
    _NewMoonEntry(2030, 6, 1, 6, false), // 旧暦6月1日
    _NewMoonEntry(2030, 6, 30, 7, false), // 旧暦7月1日
    _NewMoonEntry(2030, 7, 30, 8, false), // 旧暦8月1日
    _NewMoonEntry(2030, 8, 28, 9, false), // 旧暦9月1日
    _NewMoonEntry(2030, 9, 27, 10, false), // 旧暦10月1日
    _NewMoonEntry(2030, 10, 26, 11, false), // 旧暦11月1日
    _NewMoonEntry(2030, 11, 25, 12, false), // 旧暦12月1日
    _NewMoonEntry(2030, 12, 24, 1, false), // 旧暦1月1日
  ];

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

  /// 日干支を計算
  static EtoData calculateEto(DateTime date) {
    // 基準日: 1984年1月1日 = 甲子（きのえね）
    final baseDate = DateTime(1984, 1, 1);
    final daysDiff = date.difference(baseDate).inDays;

    // 60で割った余りが干支のインデックス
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

  /// 十二直を計算
  static JunichokuData calculateJunichoku(DateTime date) {
    // 節切りで計算（節月の十二支が「建」）

    // 当日の干支
    final eto = calculateEto(date);
    final shiIndex = _junishi.indexWhere((e) => e.$1 == eto.shi);

    // 節月（立春から始まる月）を取得
    final solarTerm = getCurrentSolarTerm(date);
    // 節月のインデックス（立春=0, 啓蟄=2, ..., 小寒=22, 大雪=20）
    // _solarTermsでは立春が21番目
    var setsugetsuIndex = (solarTerm.index - 21 + 24) % 24;
    final monthIndex = setsugetsuIndex ~/ 2; // 0-11 (寅月=0, 卯月=1, ..., 子月=10, 丑月=11)

    // その月の「建」の十二支
    // 寅月(0)→寅(2), 卯月(1)→卯(3), ..., 子月(10)→子(0), 丑月(11)→丑(1)
    final kenShiIndex = (monthIndex + 2) % 12;

    // 十二直のインデックス = (当日の十二支 - 建の十二支 + 12) % 12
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

  /// 二十八宿を計算
  static NijuhashiShukuData calculateNijuhashiShuku(DateTime date) {
    // 基準日: 2026年1月1日 = 井宿（21番目）
    final baseDate = DateTime(2026, 1, 1);
    final daysDiff = date.difference(baseDate).inDays;

    // 28で割った余り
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

  /// 二十七宿を計算
  static NijushichiShukuData calculateNijushichiShuku(DateTime date) {
    // 旧暦の日付から計算（月の宿）
    final lunarDate = _approximateLunarDate(date);
    final lunarDay = lunarDate.$2;

    // 27で割った余り
    var index = (lunarDay - 1) % 27;
    if (index < 0) index += 27;

    final shuku = _nijushichiShuku[index];

    return NijushichiShukuData(
      index: index,
      name: shuku.$1,
      nameReading: shuku.$2,
      description: shuku.$3,
    );
  }

  /// 日家九星を計算
  static KyuseiData calculateKyusei(DateTime date) {
    // 基準日: 2026年1月1日 = 三碧木星（index 2）
    final baseDate = DateTime(2026, 1, 1);
    final daysDiff = date.difference(baseDate).inDays;

    // 陽遁（1→9へ増加）・陰遁（9→1へ減少）の切り替え
    // 夏至付近で陰遁に切り替わり、冬至付近で陽遁に切り替わる
    // 簡易計算: 基準日の九星から日数を加算（9日周期）
    var index = (2 + daysDiff % 9 + 9) % 9;

    final kyusei = _kyusei[index];

    return KyuseiData(
      index: index,
      name: kyusei.$1,
      nameReading: kyusei.$2,
    );
  }

  /// 暦注（選日）を計算
  static List<RekichuData> calculateRekichu(DateTime date) {
    final rekichu = <RekichuData>[];

    // 不成就日を計算
    if (_isFujojuNichi(date)) {
      rekichu.add(const RekichuData(
        name: '不成就日',
        nameReading: 'ふじょうじゅにち',
        description: '凶日。ことに事業開始等大凶',
        isGood: false,
      ));
    }

    // 十方暮を計算
    if (_isJippogure(date)) {
      rekichu.add(const RekichuData(
        name: '十方暮',
        nameReading: 'じっぽうぐれ',
        description: '万事うまくいかない日',
        isGood: false,
      ));
    }

    // 天赦日を計算
    if (_isTenshaichi(date)) {
      rekichu.add(const RekichuData(
        name: '天赦日',
        nameReading: 'てんしゃにち',
        description: '最上の大吉日。万事に吉',
        isGood: true,
      ));
    }

    // 一粒万倍日を計算
    if (_isIchiryuManbaibi(date)) {
      rekichu.add(const RekichuData(
        name: '一粒万倍日',
        nameReading: 'いちりゅうまんばいび',
        description: '種蒔き・事始めに吉。借金は凶',
        isGood: true,
      ));
    }

    // 復日を計算
    if (_isFukubi(date)) {
      rekichu.add(const RekichuData(
        name: '復日',
        nameReading: 'ぶくにち',
        description: '慶事ますます吉、凶事ますます凶',
        isGood: true, // 条件付き
      ));
    }

    // 滅門日を計算
    if (_isMetsumonnichi(date)) {
      rekichu.add(const RekichuData(
        name: '滅門日',
        nameReading: 'めつもんにち',
        description: '凶日。何事も控えるべき日',
        isGood: false,
      ));
    }

    // 寅の日を計算
    final eto = calculateEto(date);
    if (eto.shi == '寅') {
      rekichu.add(const RekichuData(
        name: '寅の日',
        nameReading: 'とらのひ',
        description: '金運招来、旅行の出発に吉',
        isGood: true,
      ));
    }

    // 巳の日を計算
    if (eto.shi == '巳') {
      rekichu.add(const RekichuData(
        name: '巳の日',
        nameReading: 'みのひ',
        description: '弁財天の縁日、金運に吉',
        isGood: true,
      ));
    }

    // 庚申を計算
    if (eto.kanshi == '庚申') {
      rekichu.add(const RekichuData(
        name: '庚申',
        nameReading: 'こうしん',
        description: '帝釈天・青面金剛の縁日',
        isGood: true,
      ));
    }

    // 甲子を計算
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

  /// 不成就日かどうか
  static bool _isFujojuNichi(DateTime date) {
    // 不成就日は節月ごとに決まったパターン（8日周期）
    // 子月(大雪〜): 1,9,17,25  丑月(小寒〜): 2,10,18,26
    // 寅月(立春〜): 3,11,19,27 卯月(啓蟄〜): 4,12,20,28
    // 辰月(清明〜): 5,13,21,29 巳月(立夏〜): 6,14,22,30
    // 午月(芒種〜): 1,9,17,25  未月(小暑〜): 2,10,18,26
    // 申月(立秋〜): 3,11,19,27 酉月(白露〜): 4,12,20,28
    // 戌月(寒露〜): 5,13,21,29 亥月(立冬〜): 6,14,22,30

    final day = date.day;

    // 節月を取得
    final solarTerm = getCurrentSolarTerm(date);
    var setsugetsuIndex = (solarTerm.index - 21 + 24) % 24;
    final monthIndex = setsugetsuIndex ~/ 2; // 0-11

    // 節月による開始日（0:寅月=3, 1:卯月=4, ..., 10:子月=1, 11:丑月=2）
    final startDays = [3, 4, 5, 6, 1, 2, 3, 4, 5, 6, 1, 2];
    final startDay = startDays[monthIndex];

    // 8日周期のパターン
    final pattern = [startDay, startDay + 8, startDay + 16, startDay + 24];

    return pattern.contains(day);
  }

  /// 十方暮かどうか
  static bool _isJippogure(DateTime date) {
    // 甲申から癸巳までの10日間
    final eto = calculateEto(date);
    final startEto = ['甲申', '甲寅'].contains(eto.kanshi);

    // 60干支のうち、甲申(20)から癸巳(29)、甲寅(50)から癸亥(59)が十方暮
    final index = eto.index;
    return (index >= 20 && index <= 29) || (index >= 50 && index <= 59);
  }

  /// 天赦日かどうか
  static bool _isTenshaichi(DateTime date) {
    // 春: 戊寅、夏: 甲午、秋: 戊申、冬: 甲子
    final solarTerm = getCurrentSolarTerm(date);
    final eto = calculateEto(date);

    // 季節を判定（立春〜立夏前が春など）
    final seasonIndex = solarTerm.index;
    String? targetKanshi;

    if (seasonIndex >= 21 || seasonIndex < 3) {
      // 春（立春〜清明）
      targetKanshi = '戊寅';
    } else if (seasonIndex >= 3 && seasonIndex < 9) {
      // 夏（立夏〜小暑）
      targetKanshi = '甲午';
    } else if (seasonIndex >= 9 && seasonIndex < 15) {
      // 秋（立秋〜寒露）
      targetKanshi = '戊申';
    } else {
      // 冬（立冬〜大寒）
      targetKanshi = '甲子';
    }

    return eto.kanshi == targetKanshi;
  }

  /// 一粒万倍日かどうか
  static bool _isIchiryuManbaibi(DateTime date) {
    // 月ごとに決まった干支の日
    final solarTerm = getCurrentSolarTerm(date);
    final eto = calculateEto(date);

    // 節月を計算
    var setsugetsuIndex = (solarTerm.index - 21 + 24) % 24;
    final monthIndex = (setsugetsuIndex ~/ 2) + 1; // 1-12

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

  /// 復日かどうか
  static bool _isFukubi(DateTime date) {
    // 甲甲、乙乙、丙丙...のように干と支の五行が同じ日
    // 簡易計算: 特定の干支の日
    final eto = calculateEto(date);
    final fukubiKanshi = ['甲寅', '乙卯', '丙午', '丁巳', '戊辰', '戊戌', '己丑', '己未', '庚申', '辛酉', '壬子', '癸亥'];
    return fukubiKanshi.contains(eto.kanshi);
  }

  /// 滅門日かどうか
  static bool _isMetsumonnichi(DateTime date) {
    // 滅門日は節月ごとの特定の日
    // 12日周期で発生
    final day = date.day;

    // 節月を取得
    final solarTerm = getCurrentSolarTerm(date);
    var setsugetsuIndex = (solarTerm.index - 21 + 24) % 24;
    final monthIndex = setsugetsuIndex ~/ 2; // 0-11

    // 節月による滅門日（12日周期）
    final patterns = {
      0: [12, 24],  // 寅月
      1: [11, 23],  // 卯月
      2: [10, 22],  // 辰月
      3: [9, 21],   // 巳月
      4: [8, 20],   // 午月
      5: [7, 19],   // 未月
      6: [6, 18, 30], // 申月
      7: [5, 17, 29], // 酉月
      8: [4, 16, 28], // 戌月
      9: [3, 15, 27], // 亥月
      10: [12, 24], // 子月
      11: [12, 24], // 丑月
    };

    return patterns[monthIndex]?.contains(day) ?? false;
  }

  /// 今日の暦データをまとめて取得
  static Map<String, dynamic> getCalendarDataForDate(DateTime date) {
    return {
      'rokuyo': calculateRokuyo(date),
      'eto': calculateEto(date),
      'junichoku': calculateJunichoku(date),
      'nijuhashiShuku': calculateNijuhashiShuku(date),
      'nijushichiShuku': calculateNijushichiShuku(date),
      'kyusei': calculateKyusei(date),
      'solarTerm': getSolarTermForDate(date),
      'currentSolarTerm': getCurrentSolarTerm(date),
      'season72': getCurrentSeason72(date),
      'rekichu': calculateRekichu(date),
      'lunarDate': getLunarDateString(date),
    };
  }

  /// 旧暦の日付文字列を取得（例: "十一月十三日"）
  static String getLunarDateString(DateTime date) {
    final lunarDate = _approximateLunarDate(date);
    final month = lunarDate.$1;
    final day = lunarDate.$2;

    // 閏月かどうかをチェック
    bool isLeapMonth = false;
    for (final entry in _newMoonTable) {
      if (entry.year == date.year || entry.year == date.year - 1) {
        final newMoonDate = DateTime(entry.year, entry.month, entry.day);
        if (date.isAfter(newMoonDate.subtract(const Duration(hours: 12))) &&
            entry.lunarMonth == month &&
            entry.isLeapMonth) {
          isLeapMonth = true;
          break;
        }
      }
    }

    final monthNames = [
      '', '正月', '二月', '三月', '四月', '五月', '六月',
      '七月', '八月', '九月', '十月', '十一月', '十二月'
    ];

    final dayNames = [
      '', '一日', '二日', '三日', '四日', '五日', '六日', '七日', '八日', '九日', '十日',
      '十一日', '十二日', '十三日', '十四日', '十五日', '十六日', '十七日', '十八日', '十九日', '二十日',
      '廿一日', '廿二日', '廿三日', '廿四日', '廿五日', '廿六日', '廿七日', '廿八日', '廿九日', '三十日'
    ];

    final prefix = isLeapMonth ? '閏' : '';
    return '$prefix${monthNames[month]}${dayNames[day]}';
  }

  /// 旧暦の詳細情報を取得
  static LunarDateInfo getLunarDateInfo(DateTime date) {
    final lunarDate = _approximateLunarDate(date);
    final month = lunarDate.$1;
    final day = lunarDate.$2;

    // 閏月かどうかをチェック
    bool isLeapMonth = false;
    for (final entry in _newMoonTable) {
      if (entry.year == date.year || entry.year == date.year - 1) {
        final newMoonDate = DateTime(entry.year, entry.month, entry.day);
        final nextIndex = _newMoonTable.indexOf(entry) + 1;
        if (nextIndex < _newMoonTable.length) {
          final nextEntry = _newMoonTable[nextIndex];
          final nextNewMoonDate =
              DateTime(nextEntry.year, nextEntry.month, nextEntry.day);
          if (date.isAfter(
                  newMoonDate.subtract(const Duration(hours: 12))) &&
              date.isBefore(
                  nextNewMoonDate.subtract(const Duration(hours: 12))) &&
              entry.isLeapMonth) {
            isLeapMonth = true;
            break;
          }
        }
      }
    }

    return LunarDateInfo(
      month: month,
      day: day,
      isLeapMonth: isLeapMonth,
      displayString: getLunarDateString(date),
    );
  }
}

/// 旧暦日付情報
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
