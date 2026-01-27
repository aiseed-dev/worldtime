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

  // ============================================================
  // 水路部式高精度略算式（VSOP87/ELP2000-82B ベース）
  //
  // 原典: おまつさん「太陽と月の視黄経の略算式」
  //       https://omatsuja2.blogspot.com/2021/02/calcLongitude.html
  //
  // 参考: 鵺帝国「旧暦の計算法」
  //       https://nue2004.info/column/misc001/calculation.htm
  // ============================================================

  /// ユリウス年数 JY(t) を計算
  /// J2000.0 (2000年1月1日12時TT) からのユリウス年数
  static double _toJulianYear(DateTime date) {
    final jd = _toJulianDate(date);
    // J2000.0 = JD 2451545.0
    return (jd - 2451545.0) / 365.25;
  }

  /// 太陽の真黄経を計算（水路部式高精度版）
  /// 戻り値: 0-360度
  static double calculateSolarLongitudeHighPrecision(DateTime date) {
    final u = _toJulianYear(date);

    // 周期項（小さい順に加算して情報落ちを軽減）
    double lambda = 0.0;

    lambda += 0.0000025 * u * sin(_deg2rad * (240.97024 + 719.9874571 * u));
    lambda += 0.0001181 * u * sin(_deg2rad * (243.44584 + 359.9937286 * u));
    lambda += 0.00006 * sin(_deg2rad * (129.01901 + 8.9049329 * u));
    lambda += 0.00006 * sin(_deg2rad * (85.80080 + 122.9662205 * u));
    lambda -= 0.00006 * sin(_deg2rad * (109.92923 + 38.6827252 * u));
    lambda += 0.00006 * sin(_deg2rad * (334.46952 + 0.4075762 * u));
    lambda += 0.00006 * sin(_deg2rad * (145.88880 + 900.7377128 * u));
    lambda += 0.00006 * sin(_deg2rad * (126.43578 + 268.9465583 * u));
    lambda -= 0.00006 * sin(_deg2rad * (76.40919 + 9625.3576239 * u));
    lambda += 0.00007 * sin(_deg2rad * (126.98151 + 0.0561683 * u));
    lambda += 0.00007 * sin(_deg2rad * (152.05282 + 1.1903425 * u));
    lambda += 0.00008 * sin(_deg2rad * (285.44371 + 168.5907355 * u));
    lambda += 0.00009 * sin(_deg2rad * (137.73067 + 12.2211379 * u));
    lambda += 0.00012 * sin(_deg2rad * (230.80908 + 347.7725906 * u));
    lambda += 0.00012 * sin(_deg2rad * (197.10816 + 319.3175611 * u));
    lambda += 0.00012 * sin(_deg2rad * (5.38791 + 145.7784780 * u));
    lambda += 0.00014 * sin(_deg2rad * (109.75127 + 314.3692135 * u));
    lambda += 0.00016 * sin(_deg2rad * (108.03170 + 628.9402869 * u));
    lambda += 0.00016 * sin(_deg2rad * (198.78622 + 45.6245150 * u));
    lambda += 0.00018 * sin(_deg2rad * (65.11345 + 675.5532846 * u));
    lambda += 0.00020 * sin(_deg2rad * (257.27739 + 0.0038566 * u));
    lambda += 0.00028 * sin(_deg2rad * (209.06815 - 44.4341725 * u));
    lambda += 0.00029 * sin(_deg2rad * (352.56522 + 1079.9811857 * u));
    lambda -= 0.00037 * sin(_deg2rad * (200.99619 + 720.0153950 * u));
    lambda += 0.00043 * sin(_deg2rad * (235.14760 + 315.5595560 * u));
    lambda += 0.00045 * sin(_deg2rad * (157.53705 + 299.2956151 * u));
    lambda += 0.00049 * sin(_deg2rad * (248.97860 - 22.8122575 * u));
    lambda += 0.00052 * sin(_deg2rad * (332.82704 - 1.5067827 * u));
    lambda += 0.00057 * sin(_deg2rad * (29.80522 + 337.1814711 * u));
    lambda += 0.00069 * sin(_deg2rad * (153.57565 + 90.3751278 * u));
    lambda += 0.00073 * sin(_deg2rad * (333.28344 - 30.3490567 * u));
    lambda += 0.00076 * sin(_deg2rad * (132.52960 + 659.2893436 * u));
    lambda += 0.00134 * sin(_deg2rad * (81.51535 + 225.1844282 * u));
    lambda += 0.00153 * sin(_deg2rad * (343.13042 + 450.3688564 * u));
    lambda += 0.00180 * sin(_deg2rad * (242.22020 - 4452.6711152 * u));
    lambda += 0.00196 * sin(_deg2rad * (287.91793 - 0.2018598 * u));
    lambda += 0.00200 * sin(_deg2rad * (247.22117 + 329.6446718 * u));
    lambda -= 0.00478 * sin(_deg2rad * (125.03373 - 19.3413626 * u));
    lambda += 0.01999 * sin(_deg2rad * (355.04476 + 719.9874571 * u));
    lambda += 1.91463 * sin(_deg2rad * (357.52586 + 359.9937286 * u));

    // 定数項と線形項・2次項
    // 原文の280.46075°を719650.46075°に補正（冬至基準）
    // ただしここでは春分基準(0°)で計算
    lambda += 0.000000030 * u * u + 360.0076974 * u + 280.46075;

    // 0-360度に正規化
    lambda = lambda % 360.0;
    if (lambda < 0) lambda += 360.0;

    return lambda;
  }

  /// 月の真黄経を計算（水路部式高精度版）
  /// 戻り値: 0-360度
  static double calculateLunarLongitude(DateTime date) {
    final u = _toJulianYear(date);

    // 周期項（小さい順に加算）
    double lambda = 0.0;

    lambda += 0.0000047 * u * sin(_deg2rad * (357.52909 + 359.9905029 * u));
    lambda += 0.00029 * sin(_deg2rad * (280.58970 + 23221.3082593 * u));
    lambda += 0.00030 * sin(_deg2rad * (19.58410 - 40.6729418 * u));
    lambda += 0.00032 * sin(_deg2rad * (53.08650 + 4792.6428976 * u));
    lambda += 0.00032 * sin(_deg2rad * (310.02141 + 5491.9696821 * u));
    lambda += 0.00033 * sin(_deg2rad * (148.09739 + 18089.3290801 * u));
    lambda += 0.00033 * sin(_deg2rad * (113.48956 - 3494.7184317 * u));
    lambda += 0.00034 * sin(_deg2rad * (96.37637 - 3814.0359929 * u));
    lambda += 0.00035 * sin(_deg2rad * (70.34233 + 9584.6502944 * u));
    lambda += 0.00037 * sin(_deg2rad * (21.00755 + 720.0153950 * u));
    lambda += 0.00038 * sin(_deg2rad * (263.38263 - 120.0629979 * u));
    lambda += 0.00040 * sin(_deg2rad * (226.68534 - 398.7076173 * u));
    lambda += 0.00049 * sin(_deg2rad * (332.07641 + 5091.3062375 * u));
    lambda += 0.00052 * sin(_deg2rad * (66.12900 - 17450.6939578 * u));
    lambda += 0.00054 * sin(_deg2rad * (179.85287 + 19087.9547053 * u));
    lambda += 0.00055 * sin(_deg2rad * (246.36331 + 22582.6731370 * u));
    lambda += 0.00060 * sin(_deg2rad * (128.37285 + 1118.6886231 * u));
    lambda += 0.00069 * sin(_deg2rad * (216.69729 + 278.6446194 * u));
    lambda += 0.00070 * sin(_deg2rad * (264.20498 - 4853.3345598 * u));
    lambda += 0.00071 * sin(_deg2rad * (139.90503 + 4052.0076705 * u));
    lambda += 0.00076 * sin(_deg2rad * (336.05544 - 7906.7166051 * u));
    lambda += 0.00081 * sin(_deg2rad * (188.19236 + 14037.3214096 * u));
    lambda += 0.00089 * sin(_deg2rad * (321.41315 - 8586.0246692 * u));
    lambda += 0.00111 * sin(_deg2rad * (276.47024 + 19208.0177032 * u));
    lambda += 0.00122 * sin(_deg2rad * (201.09222 - 12678.7052814 * u));
    lambda += 0.00159 * sin(_deg2rad * (242.24385 + 18569.3825809 * u));
    lambda += 0.00177 * sin(_deg2rad * (4.11946 + 4013.2905561 * u));
    lambda += 0.00196 * sin(_deg2rad * (125.04550 - 19.3413618 * u));
    lambda += 0.00205 * sin(_deg2rad * (74.32136 - 3413.3725482 * u));
    lambda += 0.00207 * sin(_deg2rad * (175.05819 + 719.9810058 * u));
    lambda += 0.00212 * sin(_deg2rad * (87.45553 + 9903.9678555 * u));
    lambda += 0.00224 * sin(_deg2rad * (299.35814 - 8185.3612245 * u));
    lambda += 0.00235 * sin(_deg2rad * (252.81324 + 9224.6597915 * u));
    lambda += 0.00239 * sin(_deg2rad * (211.75548 + 998.6256252 * u));
    lambda += 0.00260 * sin(_deg2rad * (72.71937 - 13797.3939046 * u));
    lambda += 0.00269 * sin(_deg2rad * (272.39734 + 9183.9868497 * u));
    lambda += 0.00367 * sin(_deg2rad * (349.18961 + 5410.6237986 * u));
    lambda += 0.00386 * sin(_deg2rad * (111.40009 + 17810.6844607 * u));
    lambda += 0.00396 * sin(_deg2rad * (60.24759 - 1.3184887 * u));
    lambda += 0.00399 * sin(_deg2rad * (145.62648 + 18449.3195830 * u));
    lambda += 0.00404 * sin(_deg2rad * (13.13417 + 13317.3404037 * u));
    lambda += 0.00478 * sin(_deg2rad * (305.03343 - 19.3413626 * u));
    lambda += 0.00499 * sin(_deg2rad * (295.37912 + 4812.6616181 * u));
    lambda += 0.00516 * sin(_deg2rad * (197.11319 + 319.3175611 * u));
    lambda += 0.00677 * sin(_deg2rad * (53.22914 + 9265.3327332 * u));
    lambda += 0.00789 * sin(_deg2rad * (261.73408 - 4493.3440569 * u));
    lambda += 0.00855 * sin(_deg2rad * (338.52634 - 8266.7071080 * u));
    lambda += 0.01003 * sin(_deg2rad * (44.88965 + 14315.9660289 * u));
    lambda += 0.01067 * sin(_deg2rad * (203.56313 - 13038.6957844 * u));
    lambda += 0.01098 * sin(_deg2rad * (308.41941 - 4892.0516742 * u));
    lambda += 0.01253 * sin(_deg2rad * (141.50702 + 14436.0290269 * u));
    lambda += 0.01533 * sin(_deg2rad * (130.84376 + 758.6981202 * u));
    lambda += 0.03038 * sin(_deg2rad * (312.49231 + 5131.9791792 * u));
    lambda += 0.03472 * sin(_deg2rad * (117.85002 + 4452.6711152 * u));
    lambda += 0.04092 * sin(_deg2rad * (137.43412 + 4411.9981734 * u));
    lambda += 0.04576 * sin(_deg2rad * (301.82905 - 8545.3517274 * u));
    lambda += 0.05332 * sin(_deg2rad * (10.66326 + 13677.3309066 * u));
    lambda += 0.05707 * sin(_deg2rad * (76.79227 - 3773.3630511 * u));
    lambda += 0.05879 * sin(_deg2rad * (214.22639 + 638.6351223 * u));
    lambda += 0.11433 * sin(_deg2rad * (6.54381 + 9664.0403505 * u));
    lambda += 0.18512 * sin(_deg2rad * (177.52909 + 359.9905029 * u));
    lambda += 0.21362 * sin(_deg2rad * (269.92643 + 9543.9773526 * u));
    lambda += 0.65831 * sin(_deg2rad * (235.70005 + 8905.3422303 * u));
    lambda += 1.27401 * sin(_deg2rad * (79.26317 - 4133.3535540 * u));
    lambda += 6.28877 * sin(_deg2rad * (134.96312 + 4771.9886763 * u));

    // 定数項と線形項・2次項
    lambda += -0.000000133 * u * u + 4812.6788118 * u + 218.31645;

    // 0-360度に正規化
    lambda = lambda % 360.0;
    if (lambda < 0) lambda += 360.0;

    return lambda;
  }

  /// 月と太陽の黄経差を計算
  /// 戻り値: 0-360度（0度が朔、180度が望）
  static double calculateLunarPhaseAngle(DateTime date) {
    final sunLong = calculateSolarLongitudeHighPrecision(date);
    final moonLong = calculateLunarLongitude(date);

    var diff = moonLong - sunLong;
    if (diff < 0) diff += 360.0;

    return diff;
  }

  /// 指定日を含む朔（新月）の日時を求める
  /// ニュートン法で λ☽︎(t) - λ☉(t) = 0° となる時刻を探索
  static DateTime findNewMoon(DateTime nearDate) {
    // 初期推定: 現在の月齢から朔の日を推定
    final phaseAngle = calculateLunarPhaseAngle(nearDate);
    // 月は1日約12度進む（太陽との相対）
    final daysToNewMoon = -phaseAngle / 12.19;
    var estimate = nearDate.add(Duration(hours: (daysToNewMoon * 24).round()));

    // ニュートン法で収束
    for (var i = 0; i < 20; i++) {
      final angle = calculateLunarPhaseAngle(estimate);

      // 0度付近での処理（360度をまたぐ場合）
      var delta = angle;
      if (delta > 180) delta -= 360;

      // 収束判定（0.0001度 ≈ 数秒の精度）
      if (delta.abs() < 0.0001) break;

      // 補正（月は1日約12.19度進む）
      final correction = -delta / 12.19;
      estimate = estimate.add(Duration(minutes: (correction * 24 * 60).round()));
    }

    return estimate;
  }

  /// 指定日の直前の朔（新月）を求める
  /// 当日が朔の場合は当日の朔を返す
  static DateTime findPreviousNewMoon(DateTime date) {
    final currentAngle = calculateLunarPhaseAngle(date);

    // 現在の位相から直前の朔を推定
    // 位相が非常に小さい場合（朔に近い）は、当日の朔を探す
    double daysBack;
    if (currentAngle < 10) {
      // 朔に近い場合は少し戻る
      daysBack = currentAngle / 12.19 + 0.5;
    } else {
      daysBack = currentAngle / 12.19;
    }

    final searchDate = date.subtract(Duration(hours: (daysBack * 24).round()));
    final newMoon = findNewMoon(searchDate);

    // 見つかった朔が指定日より後なら、もう一朔前を探す
    if (newMoon.isAfter(date)) {
      return findNewMoon(newMoon.subtract(const Duration(days: 25)));
    }

    return newMoon;
  }

  /// 指定日の直後の朔（新月）を求める
  static DateTime findNextNewMoon(DateTime date) {
    final currentAngle = calculateLunarPhaseAngle(date);

    // 現在の位相から次の朔を推定
    double daysForward;
    if (currentAngle > 350) {
      // 朔に近い場合は少し進める
      daysForward = (360 - currentAngle) / 12.19 + 0.5;
    } else {
      daysForward = (360 - currentAngle) / 12.19;
    }

    final searchDate = date.add(Duration(hours: (daysForward * 24).round()));
    final newMoon = findNewMoon(searchDate);

    // 見つかった朔が指定日より前なら、もう一朔後を探す
    if (newMoon.isBefore(date)) {
      return findNewMoon(newMoon.add(const Duration(days: 35)));
    }

    return newMoon;
  }

  /// 指定した太陽黄経に達する日時を求める（二十四節気用）
  /// targetLongitude: 目標の太陽黄経（0-360度）
  static DateTime findSolarLongitudeDate(double targetLongitude, DateTime nearDate) {
    var estimate = nearDate;

    for (var i = 0; i < 20; i++) {
      final currentLong = calculateSolarLongitudeHighPrecision(estimate);

      var delta = targetLongitude - currentLong;
      // 0度をまたぐ場合の処理
      if (delta > 180) delta -= 360;
      if (delta < -180) delta += 360;

      // 収束判定
      if (delta.abs() < 0.0001) break;

      // 補正（太陽は1日約0.9856度進む）
      final correction = delta / 0.9856;
      estimate = estimate.add(Duration(minutes: (correction * 24 * 60).round()));
    }

    return estimate;
  }

  /// 旧暦を高精度計算で求める
  static (int month, int day, bool isLeapMonth) calculateLunarDatePrecise(DateTime date) {
    // JSTの正午で計算（朔の判定は日本時間ベース）
    final jstNoon = DateTime(date.year, date.month, date.day, 12);

    // 直前の朔を求める
    final prevNewMoon = findPreviousNewMoon(jstNoon);

    // 朔の日のJST日付を取得（朔が何日に属するか）
    final newMoonDay = DateTime(prevNewMoon.year, prevNewMoon.month, prevNewMoon.day);
    final targetDay = DateTime(date.year, date.month, date.day);

    // 朔の日から何日目か（朔の日=1日）
    final daysDiff = targetDay.difference(newMoonDay).inDays;
    var lunarDay = daysDiff + 1;

    // 範囲チェック
    if (lunarDay < 1) lunarDay = 1;
    if (lunarDay > 30) lunarDay = 30;

    // 旧暦月の決定（中気による）
    // 冬至を含む月を11月とする規則に基づく
    final lunarMonth = _determineLunarMonth(prevNewMoon);

    // 閏月判定
    final isLeapMonth = _isLeapMonthPrecise(prevNewMoon);

    return (lunarMonth, lunarDay > 30 ? 30 : lunarDay, isLeapMonth);
  }

  /// 朔が属する旧暦月を決定（中気による）
  static int _determineLunarMonth(DateTime newMoonDate) {
    // この朔から次の朔までの期間に含まれる中気を調べる
    final nextNewMoon = findNextNewMoon(newMoonDate.add(const Duration(days: 1)));

    // 朔と次の朔の太陽黄経を求める
    final sunLongStart = calculateSolarLongitudeHighPrecision(newMoonDate);
    final sunLongEnd = calculateSolarLongitudeHighPrecision(nextNewMoon);

    // 中気と対応する月（黄経順）
    // 中気は30度ごと: 春分(0°)=2月, 穀雨(30°)=3月, ...
    final zhongqiList = [
      (0.0, 2),    // 春分
      (30.0, 3),   // 穀雨
      (60.0, 4),   // 小満
      (90.0, 5),   // 夏至
      (120.0, 6),  // 大暑
      (150.0, 7),  // 処暑
      (180.0, 8),  // 秋分
      (210.0, 9),  // 霜降
      (240.0, 10), // 小雪
      (270.0, 11), // 冬至
      (300.0, 12), // 大寒
      (330.0, 1),  // 雨水
    ];

    // この朔から次の朔までに含まれる中気を探す
    for (final (zhongqiLong, month) in zhongqiList) {
      bool containsZhongqi;

      if (sunLongEnd >= sunLongStart) {
        // 通常ケース（0度をまたがない）
        containsZhongqi = zhongqiLong > sunLongStart && zhongqiLong <= sunLongEnd;
      } else {
        // 0度をまたぐケース（例: 350° → 20°）
        containsZhongqi = zhongqiLong > sunLongStart || zhongqiLong <= sunLongEnd;
      }

      if (containsZhongqi) {
        return month;
      }
    }

    // 中気がない場合は閏月（前月と同じ月番号）
    // 太陽黄経から直前の中気を推定
    var prevZhongqiLong = (sunLongStart / 30.0).floor() * 30.0;
    for (final (zhongqiLong, month) in zhongqiList) {
      if ((zhongqiLong - prevZhongqiLong).abs() < 1 ||
          (zhongqiLong - prevZhongqiLong - 360).abs() < 1) {
        return month;
      }
    }

    // フォールバック
    return ((sunLongStart / 30).floor() + 2) % 12 + 1;
  }

  /// 閏月判定（中気を含まない月が閏月）
  static bool _isLeapMonthPrecise(DateTime newMoonDate) {
    final nextNewMoon = findNextNewMoon(newMoonDate.add(const Duration(days: 1)));

    // 朔と次の朔の太陽黄経を求める
    final sunLongStart = calculateSolarLongitudeHighPrecision(newMoonDate);
    final sunLongEnd = calculateSolarLongitudeHighPrecision(nextNewMoon);

    // 中気の黄経リスト
    final zhongqiLongitudes = [0.0, 30.0, 60.0, 90.0, 120.0, 150.0, 180.0, 210.0, 240.0, 270.0, 300.0, 330.0];

    // この朔から次の朔までに中気があるかチェック
    for (final zhongqiLong in zhongqiLongitudes) {
      bool containsZhongqi;

      if (sunLongEnd >= sunLongStart) {
        containsZhongqi = zhongqiLong > sunLongStart && zhongqiLong <= sunLongEnd;
      } else {
        containsZhongqi = zhongqiLong > sunLongStart || zhongqiLong <= sunLongEnd;
      }

      if (containsZhongqi) {
        return false; // 中気があるので閏月ではない
      }
    }

    return true; // 中気がないので閏月
  }

  // ============================================================
  // 既存の互換メソッド（高精度版を使用）
  // ============================================================

  /// 太陽黄経を計算（度）- 高精度版を使用
  static double calculateSolarLongitude(DateTime date) {
    return calculateSolarLongitudeHighPrecision(date);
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
  /// 水路部式高精度略算式を使用
  static (int, int) _approximateLunarDate(DateTime date) {
    // 高精度計算を使用
    final result = calculateLunarDatePrecise(date);
    return (result.$1, result.$2);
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
    // 高精度計算を使用
    final result = calculateLunarDatePrecise(date);
    final month = result.$1;
    final day = result.$2;
    final isLeapMonth = result.$3;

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
    // 高精度計算を使用
    final result = calculateLunarDatePrecise(date);

    return LunarDateInfo(
      month: result.$1,
      day: result.$2,
      isLeapMonth: result.$3,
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
