// lib/features/ephemeris/utils/japanese_calendar_utils.dart
import 'dart:math';
import 'package:timezone/timezone.dart' as timezone;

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
  // 旧暦計算アルゴリズム（qreki_dart ベース）
  //
  // 原典: 高野英明氏の QREKI.AWK
  // 参考: qreki_dart (https://github.com/Anishishi/qreki-dart)
  //       おまつさん「太陽と月の視黄経の略算式」
  //       https://omatsuja2.blogspot.com/2021/02/calcLongitude.html
  //       鵺帝国「旧暦の計算法」
  //       https://nue2004.info/column/misc001/calculation.htm
  // ============================================================

  /// タイムゾーンオフセット（日本時間: 9時間）
  static const double _jstOffset = 9.0 / 24.0;

  /// ユリウス世紀数 t を計算
  /// J2000.0 (2000年1月1日12時UT) からのユリウス世紀数
  static double _toJulianCentury(double jd) {
    return (jd - 2451545.0) / 36525.0;
  }

  /// DateTime を通日（ordinal）に変換
  static int _toOrdinal(DateTime date) {
    // 1年1月1日からの通算日数
    final y = date.year;
    final m = date.month;
    final d = date.day;

    // 簡易的な通日計算
    final a = (14 - m) ~/ 12;
    final yy = y + 4800 - a;
    final mm = m + 12 * a - 3;

    return d + ((153 * mm + 2) ~/ 5) + 365 * yy + (yy ~/ 4) - (yy ~/ 100) + (yy ~/ 400) - 32045;
  }

  /// 太陽の黄経を計算（度）
  /// 戻り値: 0-360度
  static double calculateSolarLongitudeHighPrecision(DateTime date) {
    final jd = _toJulianDate(date);
    return _longitudeOfSun(_toJulianCentury(jd));
  }

  /// 太陽の黄経を計算（内部用、ユリウス世紀数から）
  static double _longitudeOfSun(double t) {
    // 摂動項
    double th = 0.0;
    double ang;

    // 14項の摂動テーブル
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

    // 比例項
    ang = (36000.7695 * t) % 360.0;
    ang = (ang + 280.4659) % 360.0;
    th = (th + ang) % 360.0;

    // 追加補正
    th += (0.0048 * t - 0.0004 * cos(_deg2rad * ((35999.04 * t + 267.52) % 360.0)) -
           0.0004 * cos(_deg2rad * ((24381.68 * t + 132.87) % 360.0)));

    th += 1.9147 * cos(_deg2rad * ((35999.04 * t + 267.52) % 360.0));

    th = th % 360.0;
    if (th < 0) th += 360.0;

    return th;
  }

  /// 月の黄経を計算（度）
  /// 戻り値: 0-360度
  static double calculateLunarLongitude(DateTime date) {
    final jd = _toJulianDate(date);
    return _longitudeOfMoon(_toJulianCentury(jd));
  }

  /// 月の黄経を計算（内部用、ユリウス世紀数から）
  static double _longitudeOfMoon(double t) {
    // 摂動項
    double th = 0.0;
    double ang;

    // 64項の摂動テーブル
    final perturbations = [
      [2322131.0, 191.0, 0.0003],
      [4067.0, 70.0, 0.0003],
      [549197.0, 220.0, 0.0003],
      [1808933.0, 58.0, 0.0003],
      [349472.0, 337.0, 0.0003],
      [381404.0, 354.0, 0.0003],
      [958465.0, 340.0, 0.0003],
      [12006.0, 187.0, 0.0004],
      [39871.0, 223.0, 0.0004],
      [509131.0, 242.0, 0.0005],
      [1745069.0, 24.0, 0.0005],
      [1908795.0, 90.0, 0.0005],
      [2258267.0, 156.0, 0.0006],
      [111869.0, 38.0, 0.0006],
      [27864.0, 127.0, 0.0007],
      [485333.0, 186.0, 0.0007],
      [405201.0, 50.0, 0.0007],
      [790672.0, 114.0, 0.0007],
      [1403732.0, 98.0, 0.0008],
      [858602.0, 129.0, 0.0009],
      [1920802.0, 186.0, 0.0011],
      [1267871.0, 249.0, 0.0012],
      [1856938.0, 152.0, 0.0016],
      [401329.0, 274.0, 0.0018],
      [341337.0, 16.0, 0.0021],
      [71998.0, 85.0, 0.0021],
      [990397.0, 357.0, 0.0021],
      [818536.0, 151.0, 0.0022],
      [922466.0, 163.0, 0.0023],
      [99863.0, 122.0, 0.0024],
      [1379739.0, 17.0, 0.0026],
      [918399.0, 182.0, 0.0027],
      [1934.0, 145.0, 0.0028],
      [541062.0, 259.0, 0.0037],
      [1781068.0, 21.0, 0.0038],
      [133.0, 29.0, 0.0040],
      [1844932.0, 56.0, 0.0040],
      [1331734.0, 283.0, 0.0040],
      [481266.0, 205.0, 0.0050],
      [31932.0, 107.0, 0.0052],
      [926533.0, 323.0, 0.0068],
      [449334.0, 188.0, 0.0079],
      [826671.0, 111.0, 0.0085],
      [1431597.0, 315.0, 0.0100],
      [68597.0, 341.0, 0.0107],
      [1303870.0, 246.0, 0.0110],
      [513198.0, 222.0, 0.0125],
      [445267.0, 27.0, 0.0148],
      [441199.0, 47.0, 0.0163],
      [854535.0, 148.0, 0.0200],
      [377336.0, 13.0, 0.0206],
      [63864.0, 124.0, 0.0267],
      [966404.0, 276.0, 0.0282],
      [35999.0, 87.0, 0.0348],
      [954397.0, 179.0, 0.0559],
      [890534.0, 145.0, 0.0685],
      [413335.0, 10.0, 0.0758],
      [477199.0, 222.0, 0.0795],
      [44298.0, 0.0, 0.1000],
      [1367733.0, 280.0, 0.1054],
      [377336.0, 13.0, 0.1233],
      [63864.0, 124.0, 0.1265],
      [966404.0, 276.0, 0.1533],
      [35999.0, 87.0, 0.1753],
      [954397.0, 179.0, 0.2136],
      [890534.0, 145.0, 0.2316],
      [413335.0, 10.0, 0.3106],
      [477199.0, 222.0, 0.5512],
      [477198.868, 44.963, 6.2888],
    ];

    for (final entry in perturbations) {
      ang = (entry[0] * t + entry[1]) % 360.0;
      th += entry[2] * cos(_deg2rad * ang);
    }

    // 比例項
    ang = (481267.8809 * t) % 360.0;
    ang = (ang + 218.3162) % 360.0;
    th = (th + ang) % 360.0;

    if (th < 0) th += 360.0;

    return th;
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

  /// ユリウス日から朔（新月）を求める
  static double _sakuFromJD(double tm, double tz) {
    // 小数部と整数部を分離
    double tm1 = (tm - 2451545.0).floorToDouble();
    double tm2 = tm - 2451545.0 - tm1;
    tm2 -= tz;

    // 反復計算で朔を求める
    for (var i = 0; i < 30; i++) {
      final t = (tm2 + 0.5) / 36525.0 + tm1 / 36525.0;
      final sunLong = _longitudeOfSun(t);
      final moonLong = _longitudeOfMoon(t);

      var deltaRm = moonLong - sunLong;

      // 春分点付近の補正
      if (moonLong < 20 && sunLong > 340) {
        deltaRm += 360.0;
      } else if (sunLong < 20 && moonLong > 340) {
        deltaRm -= 360.0;
      }

      // 収束判定
      if ((deltaRm).abs() <= 0.00001) {
        break;
      }

      // 時刻補正
      final correction = deltaRm * 29.530589 / 360.0;
      tm2 -= correction;

      if (tm2 < 0) {
        tm2 += 1;
        tm1 -= 1;
      }

      // 収束しない場合のリセット
      if (i == 15) {
        tm1 = (tm - 2451545.0 - 26).floorToDouble();
        tm2 = tm - 2451545.0 - tm1 - tz;
      }
    }

    return tm1 + tm2 + 2451545.0 + tz;
  }

  /// ユリウス日から中気を求める
  static double _chukiFromJD(double tm, double tz) {
    // 中気を含む日の正午
    double tm1 = (tm - 2451545.0).floorToDouble();
    double tm2 = tm - 2451545.0 - tm1;
    tm2 -= tz;

    // 現在の太陽黄経
    final t = (tm2 + 0.5) / 36525.0 + tm1 / 36525.0;
    var sunLong = _longitudeOfSun(t);

    // 次の中気の黄経（30度刻み）
    var targetLong = 30.0 * ((sunLong / 30.0).floor() + 1);

    // 反復計算で中気を求める
    for (var i = 0; i < 30; i++) {
      final t2 = (tm2 + 0.5) / 36525.0 + tm1 / 36525.0;
      sunLong = _longitudeOfSun(t2);

      var delta = targetLong - sunLong;

      // 0度をまたぐ場合の補正
      if (targetLong == 360 && sunLong < 20) {
        delta = -sunLong;
      }
      if (targetLong == 0 && sunLong > 340) {
        delta = 360 - sunLong;
      }

      // 収束判定
      if (delta.abs() <= 0.00001) {
        break;
      }

      // 時刻補正（太陽は1日約1度進む）
      final correction = delta;
      tm2 += correction;

      if (tm2 > 1) {
        tm2 -= 1;
        tm1 += 1;
      }
    }

    return tm1 + tm2 + 2451545.0 + tz;
  }

  /// ユリウス日から直前の冬至を求める（旧暦計算用）
  /// 冬至は太陽黄経270°
  static double _findWinterSolstice(double tm, double tz) {
    double tm1 = (tm - 2451545.0).floorToDouble();
    double tm2 = tm - 2451545.0 - tm1;
    tm2 -= tz;

    // 現在の太陽黄経
    final t = (tm2 + 0.5) / 36525.0 + tm1 / 36525.0;
    var sunLong = _longitudeOfSun(t);

    // 冬至の黄経は270°
    const targetLong = 270.0;

    // 現在の太陽黄経から冬至までの日数を推定
    double daysBack;
    if (sunLong >= 270) {
      // 冬至後: 270°から現在の黄経までの差分
      daysBack = (sunLong - 270) / 0.9856;
    } else {
      // 冬至前: 前年の冬至まで戻る
      daysBack = (sunLong + 90) / 0.9856; // sunLong + (360 - 270) = sunLong + 90
    }

    // 冬至付近に移動
    tm2 -= daysBack;
    while (tm2 < 0) {
      tm2 += 1;
      tm1 -= 1;
    }
    while (tm2 > 1) {
      tm2 -= 1;
      tm1 += 1;
    }

    // 反復計算で冬至を求める
    for (var i = 0; i < 30; i++) {
      final t2 = (tm2 + 0.5) / 36525.0 + tm1 / 36525.0;
      sunLong = _longitudeOfSun(t2);

      var delta = sunLong - targetLong;

      // 270°をまたぐ場合の補正
      if (delta > 180) delta -= 360;
      if (delta < -180) delta += 360;

      // 収束判定
      if (delta.abs() <= 0.00001) {
        break;
      }

      // 時刻補正（太陽は1日約0.9856度進む）
      tm2 -= delta / 0.9856;

      while (tm2 < 0) {
        tm2 += 1;
        tm1 -= 1;
      }
      while (tm2 > 1) {
        tm2 -= 1;
        tm1 += 1;
      }
    }

    return tm1 + tm2 + 2451545.0 + tz;
  }

  /// 指定日を含む朔（新月）の日時を求める
  static DateTime findNewMoon(DateTime nearDate) {
    final jd = _toJulianDate(nearDate);
    final sakuJd = _sakuFromJD(jd, _jstOffset);
    return _julianToDateTime(sakuJd);
  }

  /// 指定日の直前の朔（新月）を求める
  static DateTime findPreviousNewMoon(DateTime date) {
    final jd = _toJulianDate(date);
    // 少し前から探索
    final sakuJd = _sakuFromJD(jd - 1, _jstOffset);

    // 見つかった朔が指定日より後なら、さらに前を探す
    if (sakuJd > jd) {
      return _julianToDateTime(_sakuFromJD(jd - 30, _jstOffset));
    }

    return _julianToDateTime(sakuJd);
  }

  /// 指定日の直後の朔（新月）を求める
  static DateTime findNextNewMoon(DateTime date) {
    final jd = _toJulianDate(date);
    // 少し後から探索
    final sakuJd = _sakuFromJD(jd + 30, _jstOffset);

    // 見つかった朔が指定日より前なら、さらに後を探す
    if (sakuJd <= jd) {
      return _julianToDateTime(_sakuFromJD(jd + 60, _jstOffset));
    }

    return _julianToDateTime(sakuJd);
  }

  /// ユリウス日からDateTimeに変換
  static DateTime _julianToDateTime(double jd) {
    final z = (jd + 0.5).floor();
    final f = jd + 0.5 - z;

    int a;
    if (z < 2299161) {
      a = z;
    } else {
      final alpha = ((z - 1867216.25) / 36524.25).floor();
      a = z + 1 + alpha - (alpha ~/ 4);
    }

    final b = a + 1524;
    final c = ((b - 122.1) / 365.25).floor();
    final d = (365.25 * c).floor();
    final e = ((b - d) / 30.6001).floor();

    final day = b - d - (30.6001 * e).floor();
    final month = e < 14 ? e - 1 : e - 13;
    final year = month > 2 ? c - 4716 : c - 4715;

    final hours = f * 24;
    final hour = hours.floor();
    final minutes = (hours - hour) * 60;
    final minute = minutes.floor();

    return DateTime(year, month, day, hour, minute);
  }

  /// 指定した太陽黄経に達する日時を求める（二十四節気用）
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

  /// 旧暦を計算（qreki_dart アルゴリズム）
  /// 入力は任意のタイムゾーンのDateTime（UTCに変換して計算）
  static (int month, int day, bool isLeapMonth) calculateLunarDatePrecise(DateTime date) {
    // JSTタイムゾーンを取得
    final jst = timezone.getLocation('Asia/Tokyo');

    // 入力日をJSTに変換して、JST日付を取得
    final utcDate = date.toUtc();
    final jstDate = timezone.TZDateTime.from(utcDate, jst);

    // JST正午のUTC時刻を計算
    // JST正午 = UTC 03:00
    final jstNoonUtc = DateTime.utc(jstDate.year, jstDate.month, jstDate.day, 3);
    final tm = _toJulianDate(jstNoonUtc);
    const tzOffset = _jstOffset;

    // 直前の冬至を求める（旧暦の基準点）
    // 冬至は太陽黄経270°
    final nibun = _findWinterSolstice(tm, tzOffset);

    // 中気を4つ求める
    final chuki = <double>[0, 0, 0, 0];
    chuki[0] = _chukiFromJD(nibun, tzOffset);
    for (var i = 1; i < 4; i++) {
      chuki[i] = _chukiFromJD(chuki[i - 1] + 32, tzOffset);
    }

    // 朔を5つ求める
    final saku = <double>[0, 0, 0, 0, 0];
    saku[0] = _sakuFromJD(nibun, tzOffset);

    // 最初の朔が冬至より後なら、もう1つ前の朔を探す
    if (saku[0] > nibun) {
      saku[0] = _sakuFromJD(saku[0] - 30, tzOffset);
    }

    for (var i = 1; i < 5; i++) {
      saku[i] = _sakuFromJD(saku[i - 1] + 30, tzOffset);
      // 間隔が26日以内なら再計算
      if ((saku[i] - saku[i - 1]).abs() <= 26) {
        saku[i] = _sakuFromJD(saku[i - 1] + 35, tzOffset);
      }
    }

    // 閏月判定
    // 4番目の朔が4番目の中気より前なら閏月がある
    // sakuとchukiはtzOffset込みで返されるので、比較時はそのまま使用
    final hasLeapMonth = saku[4].floor() <= chuki[3].floor();

    // JDをJST日付の通日に変換するヘルパー
    // JDはtzOffset込みで返されるので、それを考慮してJST日付を取得
    // JST午前0時 = UT 15:00 = JD integer + 0.125
    // JD(with tz) を JST日付に変換: (jd - 0.5).floor()
    int jdToJstDay(double jdWithTz) {
      // tzOffset込みのJDから0.5を引いてfloorすると、JST日付が得られる
      // 例: JD 2461059.0 (noon UT) + tz(0.375) = 2461059.375 (21:00 JST)
      //     -> (2461059.375 - 0.5).floor() = 2461058
      // これは正しいJST日付の「通日」を表す
      return (jdWithTz - 0.5).floor();
    }

    // 月名を設定
    final monthData = <List<dynamic>>[];
    if (hasLeapMonth) {
      // 閏月がある場合
      // 各朔と中気の関係を調べて閏月を決定
      var leapFound = false;
      var monthNum = 11; // 冬至を含む月は11月

      for (var i = 0; i < 5; i++) {
        final sakuJstDay = jdToJstDay(saku[i]);

        // 最初の月（i=0）は冬至を含むので絶対に閏月ではない
        if (i == 0) {
          monthData.add([monthNum, 0, sakuJstDay]);
          monthNum = (monthNum % 12) + 1;
          continue;
        }

        // この朔の次の中気を探す
        int? chukiIdx;
        for (var j = 0; j < 4; j++) {
          if (jdToJstDay(chuki[j]) > sakuJstDay) {
            // 次の朔より前に中気があるか
            if (i < 4 && jdToJstDay(chuki[j]) < jdToJstDay(saku[i + 1])) {
              chukiIdx = j;
            }
            break;
          }
        }

        if (!leapFound && chukiIdx == null) {
          // 中気がない月 = 閏月
          monthData.add([monthNum, 1, sakuJstDay]); // [月, 閏フラグ, 朔日]
          leapFound = true;
        } else {
          monthData.add([monthNum, 0, sakuJstDay]);
          monthNum = (monthNum % 12) + 1;
        }
      }
    } else {
      // 閏月がない場合
      var monthNum = 11;
      for (var i = 0; i < 5; i++) {
        monthData.add([monthNum, 0, jdToJstDay(saku[i])]);
        monthNum = (monthNum % 12) + 1;
      }
    }

    // 対象日がどの月に属するか
    // tmにtzOffsetを加えてJST JDにし、同じjdToJstDayで変換
    final targetDay = jdToJstDay(tm + tzOffset);
    var lunarMonth = 1;
    var lunarDay = 1;
    var isLeapMonth = false;

    for (var i = 4; i >= 0; i--) {
      if (targetDay >= monthData[i][2]) {
        lunarMonth = monthData[i][0] as int;
        isLeapMonth = monthData[i][1] == 1;
        lunarDay = targetDay - (monthData[i][2] as int) + 1;
        break;
      }
    }

    // 年の調整（11月、12月は前年の旧暦年）
    // 注: この関数は月と日のみを返すため、年の調整は必要ない

    // 範囲チェック
    if (lunarDay < 1) lunarDay = 1;
    if (lunarDay > 30) lunarDay = 30;

    return (lunarMonth, lunarDay, isLeapMonth);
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
