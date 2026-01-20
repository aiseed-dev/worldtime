// タイムゾーンデータ（自動生成）
// Generated: 2026-01-12T18:47:18.242214
// Do not edit manually. Run scripts/timezone_data/generate_all.py to regenerate.

/// タイムゾーン略称情報
class TimezoneAbbr {
  final String? standard;
  final String? standardEn;
  final String? standardJa;
  final String? daylight;
  final String? daylightEn;
  final String? daylightJa;

  const TimezoneAbbr({
    this.standard,
    this.standardEn,
    this.standardJa,
    this.daylight,
    this.daylightEn,
    this.daylightJa,
  });
}

/// タイムゾーン情報
class TimezoneInfo {
  final String? regionEn;
  final String? regionJa;
  final TimezoneAbbr abbr;
  final bool hasDst;
  final String? notes;

  const TimezoneInfo({
    this.regionEn,
    this.regionJa,
    required this.abbr,
    this.hasDst = false,
    this.notes,
  });
}

/// タイムゾーンデータマップ
const Map<String, TimezoneInfo> timezoneData = {
  'Europe/Andorra': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CET',
      standardEn: 'Central European Time',
      standardJa: '中央ヨーロッパ時間',
      daylight: 'CEST',
      daylightEn: 'Central European Summer Time',
      daylightJa: '中央ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Asia/Dubai': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+04',
    ),
    hasDst: false,
  ),
  'Asia/Kabul': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+0430',
    ),
    hasDst: false,
  ),
  'America/Antigua': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'AST',
      standardEn: 'Atlantic Standard Time',
      standardJa: '大西洋標準時',
    ),
    hasDst: false,
  ),
  'America/Anguilla': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'AST',
      standardEn: 'Atlantic Standard Time',
      standardJa: '大西洋標準時',
    ),
    hasDst: false,
  ),
  'Europe/Tirane': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CET',
      standardEn: 'Central European Time',
      standardJa: '中央ヨーロッパ時間',
      daylight: 'CEST',
      daylightEn: 'Central European Summer Time',
      daylightJa: '中央ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Asia/Yerevan': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+04',
    ),
    hasDst: false,
  ),
  'Africa/Luanda': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'WAT',
      standardEn: 'West Africa Time',
      standardJa: '西アフリカ時間',
    ),
    hasDst: false,
  ),
  'Antarctica/McMurdo': TimezoneInfo(
    regionEn: 'New Zealand time - McMurdo, South Pole',
    regionJa: 'ニュージーランド時間 - マクマード、南極点',
    abbr: TimezoneAbbr(
      standard: 'NZST',
      standardEn: 'New Zealand Standard Time',
      standardJa: 'ニュージーランド標準時',
      daylight: 'NZDT',
      daylightEn: 'New Zealand Daylight Time',
      daylightJa: 'ニュージーランド夏時間',
    ),
    hasDst: true,
  ),
  'Antarctica/Casey': TimezoneInfo(
    regionEn: 'Casey',
    regionJa: 'ケーシー基地',
    abbr: TimezoneAbbr(
      standard: '+08',
    ),
    hasDst: false,
  ),
  'Antarctica/Davis': TimezoneInfo(
    regionEn: 'Davis',
    regionJa: 'デービス基地',
    abbr: TimezoneAbbr(
      standard: '+07',
    ),
    hasDst: false,
  ),
  'Antarctica/DumontDUrville': TimezoneInfo(
    regionEn: 'Dumont-d\'Urville',
    regionJa: 'デュモン・デュルヴィル基地',
    abbr: TimezoneAbbr(
      standard: '+10',
    ),
    hasDst: false,
  ),
  'Antarctica/Mawson': TimezoneInfo(
    regionEn: 'Mawson',
    regionJa: 'モーソン基地',
    abbr: TimezoneAbbr(
      standard: '+05',
    ),
    hasDst: false,
  ),
  'Antarctica/Palmer': TimezoneInfo(
    regionEn: 'Palmer',
    regionJa: 'パーマー基地',
    abbr: TimezoneAbbr(
      standard: '-03',
    ),
    hasDst: false,
  ),
  'Antarctica/Rothera': TimezoneInfo(
    regionEn: 'Rothera',
    regionJa: 'ロゼラ基地',
    abbr: TimezoneAbbr(
      standard: '-03',
    ),
    hasDst: false,
  ),
  'Antarctica/Syowa': TimezoneInfo(
    regionEn: 'Syowa',
    regionJa: '昭和基地',
    abbr: TimezoneAbbr(
      standard: '+03',
    ),
    hasDst: false,
  ),
  'Antarctica/Troll': TimezoneInfo(
    regionEn: 'Troll',
    regionJa: 'トロール基地',
    abbr: TimezoneAbbr(
      standard: '+00',
      daylight: '+02',
    ),
    hasDst: true,
  ),
  'Antarctica/Vostok': TimezoneInfo(
    regionEn: 'Vostok',
    regionJa: 'ボストーク基地',
    abbr: TimezoneAbbr(
      standard: '+05',
    ),
    hasDst: false,
  ),
  'America/Argentina/Buenos_Aires': TimezoneInfo(
    regionEn: 'Buenos Aires (BA, CF)',
    regionJa: 'ブエノスアイレス (BA, CF)',
    abbr: TimezoneAbbr(
      standard: '-03',
    ),
    hasDst: false,
  ),
  'America/Argentina/Cordoba': TimezoneInfo(
    regionEn: 'Argentina (most areas: CB, CC, CN, ER, FM, MN, SE, SF)',
    regionJa: 'アルゼンチン (大部分: CB, CC, CN, ER, FM, MN, SE, SF)',
    abbr: TimezoneAbbr(
      standard: '-03',
    ),
    hasDst: false,
  ),
  'America/Argentina/Salta': TimezoneInfo(
    regionEn: 'Salta (SA, LP, NQ, RN)',
    regionJa: 'サルタ (SA, LP, NQ, RN)',
    abbr: TimezoneAbbr(
      standard: '-03',
    ),
    hasDst: false,
  ),
  'America/Argentina/Jujuy': TimezoneInfo(
    regionEn: 'Jujuy (JY)',
    regionJa: 'フフイ (JY)',
    abbr: TimezoneAbbr(
      standard: '-03',
    ),
    hasDst: false,
  ),
  'America/Argentina/Tucuman': TimezoneInfo(
    regionEn: 'Tucuman (TM)',
    regionJa: 'トゥクマン (TM)',
    abbr: TimezoneAbbr(
      standard: '-03',
    ),
    hasDst: false,
  ),
  'America/Argentina/Catamarca': TimezoneInfo(
    regionEn: 'Catamarca (CT), Chubut (CH)',
    regionJa: 'カタマルカ (CT)、チュブト (CH)',
    abbr: TimezoneAbbr(
      standard: '-03',
    ),
    hasDst: false,
  ),
  'America/Argentina/La_Rioja': TimezoneInfo(
    regionEn: 'La Rioja (LR)',
    regionJa: 'ラ・リオハ (LR)',
    abbr: TimezoneAbbr(
      standard: '-03',
    ),
    hasDst: false,
  ),
  'America/Argentina/San_Juan': TimezoneInfo(
    regionEn: 'San Juan (SJ)',
    regionJa: 'サン・フアン (SJ)',
    abbr: TimezoneAbbr(
      standard: '-03',
    ),
    hasDst: false,
  ),
  'America/Argentina/Mendoza': TimezoneInfo(
    regionEn: 'Mendoza (MZ)',
    regionJa: 'メンドーサ (MZ)',
    abbr: TimezoneAbbr(
      standard: '-03',
    ),
    hasDst: false,
  ),
  'America/Argentina/San_Luis': TimezoneInfo(
    regionEn: 'San Luis (SL)',
    regionJa: 'サン・ルイス (SL)',
    abbr: TimezoneAbbr(
      standard: '-03',
    ),
    hasDst: false,
  ),
  'America/Argentina/Rio_Gallegos': TimezoneInfo(
    regionEn: 'Santa Cruz (SC)',
    regionJa: 'サンタクルス (SC)',
    abbr: TimezoneAbbr(
      standard: '-03',
    ),
    hasDst: false,
  ),
  'America/Argentina/Ushuaia': TimezoneInfo(
    regionEn: 'Tierra del Fuego (TF)',
    regionJa: 'ティエラ・デル・フエゴ (TF)',
    abbr: TimezoneAbbr(
      standard: '-03',
    ),
    hasDst: false,
  ),
  'Pacific/Pago_Pago': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'SST',
    ),
    hasDst: false,
  ),
  'Europe/Vienna': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CET',
      standardEn: 'Central European Time',
      standardJa: '中央ヨーロッパ時間',
      daylight: 'CEST',
      daylightEn: 'Central European Summer Time',
      daylightJa: '中央ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Australia/Lord_Howe': TimezoneInfo(
    regionEn: 'Lord Howe Island',
    regionJa: 'ロード・ハウ島',
    abbr: TimezoneAbbr(
      standard: '+1030',
      daylight: '+11',
    ),
    hasDst: true,
  ),
  'Antarctica/Macquarie': TimezoneInfo(
    regionEn: 'Macquarie Island',
    regionJa: 'マッコーリー島',
    abbr: TimezoneAbbr(
      standard: 'AEST',
      standardEn: 'Australian Eastern Standard Time',
      standardJa: 'オーストラリア東部標準時',
      daylight: 'AEDT',
      daylightEn: 'Australian Eastern Daylight Time',
      daylightJa: 'オーストラリア東部夏時間',
    ),
    hasDst: true,
  ),
  'Australia/Hobart': TimezoneInfo(
    regionEn: 'Tasmania',
    regionJa: 'タスマニア',
    abbr: TimezoneAbbr(
      standard: 'AEST',
      standardEn: 'Australian Eastern Standard Time',
      standardJa: 'オーストラリア東部標準時',
      daylight: 'AEDT',
      daylightEn: 'Australian Eastern Daylight Time',
      daylightJa: 'オーストラリア東部夏時間',
    ),
    hasDst: true,
  ),
  'Australia/Melbourne': TimezoneInfo(
    regionEn: 'Victoria',
    regionJa: 'ビクトリア',
    abbr: TimezoneAbbr(
      standard: 'AEST',
      standardEn: 'Australian Eastern Standard Time',
      standardJa: 'オーストラリア東部標準時',
      daylight: 'AEDT',
      daylightEn: 'Australian Eastern Daylight Time',
      daylightJa: 'オーストラリア東部夏時間',
    ),
    hasDst: true,
  ),
  'Australia/Sydney': TimezoneInfo(
    regionEn: 'New South Wales (most areas)',
    regionJa: 'ニューサウスウェールズ (大部分)',
    abbr: TimezoneAbbr(
      standard: 'AEST',
      standardEn: 'Australian Eastern Standard Time',
      standardJa: 'オーストラリア東部標準時',
      daylight: 'AEDT',
      daylightEn: 'Australian Eastern Daylight Time',
      daylightJa: 'オーストラリア東部夏時間',
    ),
    hasDst: true,
  ),
  'Australia/Broken_Hill': TimezoneInfo(
    regionEn: 'New South Wales (Yancowinna)',
    regionJa: 'ニューサウスウェールズ (ヤンカウィナ)',
    abbr: TimezoneAbbr(
      standard: 'ACST',
      standardEn: 'Australian Central Standard Time',
      standardJa: 'オーストラリア中部標準時',
      daylight: 'ACDT',
      daylightEn: 'Australian Central Daylight Time',
      daylightJa: 'オーストラリア中部夏時間',
    ),
    hasDst: true,
  ),
  'Australia/Brisbane': TimezoneInfo(
    regionEn: 'Queensland (most areas)',
    regionJa: 'クイーンズランド (大部分)',
    abbr: TimezoneAbbr(
      standard: 'AEST',
      standardEn: 'Australian Eastern Standard Time',
      standardJa: 'オーストラリア東部標準時',
    ),
    hasDst: false,
  ),
  'Australia/Lindeman': TimezoneInfo(
    regionEn: 'Queensland (Whitsunday Islands)',
    regionJa: 'クイーンズランド (ウィットサンデー諸島)',
    abbr: TimezoneAbbr(
      standard: 'AEST',
      standardEn: 'Australian Eastern Standard Time',
      standardJa: 'オーストラリア東部標準時',
    ),
    hasDst: false,
  ),
  'Australia/Adelaide': TimezoneInfo(
    regionEn: 'South Australia',
    regionJa: '南オーストラリア',
    abbr: TimezoneAbbr(
      standard: 'ACST',
      standardEn: 'Australian Central Standard Time',
      standardJa: 'オーストラリア中部標準時',
      daylight: 'ACDT',
      daylightEn: 'Australian Central Daylight Time',
      daylightJa: 'オーストラリア中部夏時間',
    ),
    hasDst: true,
  ),
  'Australia/Darwin': TimezoneInfo(
    regionEn: 'Northern Territory',
    regionJa: 'ノーザンテリトリー',
    abbr: TimezoneAbbr(
      standard: 'ACST',
      standardEn: 'Australian Central Standard Time',
      standardJa: 'オーストラリア中部標準時',
    ),
    hasDst: false,
  ),
  'Australia/Perth': TimezoneInfo(
    regionEn: 'Western Australia (most areas)',
    regionJa: '西オーストラリア (大部分)',
    abbr: TimezoneAbbr(
      standard: 'AWST',
      standardEn: 'Australian Western Standard Time',
      standardJa: 'オーストラリア西部標準時',
    ),
    hasDst: false,
  ),
  'Australia/Eucla': TimezoneInfo(
    regionEn: 'Western Australia (Eucla)',
    regionJa: '西オーストラリア (ユークラ)',
    abbr: TimezoneAbbr(
      standard: '+0845',
    ),
    hasDst: false,
  ),
  'America/Aruba': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'AST',
      standardEn: 'Atlantic Standard Time',
      standardJa: '大西洋標準時',
    ),
    hasDst: false,
  ),
  'Europe/Mariehamn': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'EET',
      standardEn: 'Eastern European Time',
      standardJa: '東ヨーロッパ時間',
      daylight: 'EEST',
      daylightEn: 'Eastern European Summer Time',
      daylightJa: '東ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Asia/Baku': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+04',
    ),
    hasDst: false,
  ),
  'Europe/Sarajevo': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CET',
      standardEn: 'Central European Time',
      standardJa: '中央ヨーロッパ時間',
      daylight: 'CEST',
      daylightEn: 'Central European Summer Time',
      daylightJa: '中央ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'America/Barbados': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'AST',
      standardEn: 'Atlantic Standard Time',
      standardJa: '大西洋標準時',
    ),
    hasDst: false,
  ),
  'Asia/Dhaka': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+06',
    ),
    hasDst: false,
  ),
  'Europe/Brussels': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CET',
      standardEn: 'Central European Time',
      standardJa: '中央ヨーロッパ時間',
      daylight: 'CEST',
      daylightEn: 'Central European Summer Time',
      daylightJa: '中央ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Africa/Ouagadougou': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'GMT',
      standardEn: 'Greenwich Mean Time',
      standardJa: 'グリニッジ標準時',
    ),
    hasDst: false,
  ),
  'Europe/Sofia': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'EET',
      standardEn: 'Eastern European Time',
      standardJa: '東ヨーロッパ時間',
      daylight: 'EEST',
      daylightEn: 'Eastern European Summer Time',
      daylightJa: '東ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Asia/Bahrain': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+03',
    ),
    hasDst: false,
  ),
  'Africa/Bujumbura': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CAT',
      standardEn: 'Central Africa Time',
      standardJa: '中央アフリカ時間',
    ),
    hasDst: false,
  ),
  'Africa/Porto-Novo': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'WAT',
      standardEn: 'West Africa Time',
      standardJa: '西アフリカ時間',
    ),
    hasDst: false,
  ),
  'America/St_Barthelemy': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'AST',
      standardEn: 'Atlantic Standard Time',
      standardJa: '大西洋標準時',
    ),
    hasDst: false,
  ),
  'Atlantic/Bermuda': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'AST',
      standardEn: 'Atlantic Standard Time',
      standardJa: '大西洋標準時',
      daylight: 'ADT',
      daylightEn: 'Atlantic Daylight Time',
      daylightJa: '大西洋夏時間',
    ),
    hasDst: true,
  ),
  'Asia/Brunei': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+08',
    ),
    hasDst: false,
  ),
  'America/La_Paz': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '-04',
    ),
    hasDst: false,
  ),
  'America/Kralendijk': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'AST',
      standardEn: 'Atlantic Standard Time',
      standardJa: '大西洋標準時',
    ),
    hasDst: false,
  ),
  'America/Noronha': TimezoneInfo(
    regionEn: 'Atlantic islands',
    regionJa: '大西洋諸島',
    abbr: TimezoneAbbr(
      standard: '-02',
    ),
    hasDst: false,
  ),
  'America/Belem': TimezoneInfo(
    regionEn: 'Para (east), Amapa',
    regionJa: 'パラー (東部)、アマパー',
    abbr: TimezoneAbbr(
      standard: '-03',
    ),
    hasDst: false,
  ),
  'America/Fortaleza': TimezoneInfo(
    regionEn: 'Brazil (northeast: MA, PI, CE, RN, PB)',
    regionJa: 'ブラジル (北東部: MA, PI, CE, RN, PB)',
    abbr: TimezoneAbbr(
      standard: '-03',
    ),
    hasDst: false,
  ),
  'America/Recife': TimezoneInfo(
    regionEn: 'Pernambuco',
    regionJa: 'ペルナンブーコ',
    abbr: TimezoneAbbr(
      standard: '-03',
    ),
    hasDst: false,
  ),
  'America/Araguaina': TimezoneInfo(
    regionEn: 'Tocantins',
    regionJa: 'トカンチンス',
    abbr: TimezoneAbbr(
      standard: '-03',
    ),
    hasDst: false,
  ),
  'America/Maceio': TimezoneInfo(
    regionEn: 'Alagoas, Sergipe',
    regionJa: 'アラゴアス、セルジッペ',
    abbr: TimezoneAbbr(
      standard: '-03',
    ),
    hasDst: false,
  ),
  'America/Bahia': TimezoneInfo(
    regionEn: 'Bahia',
    regionJa: 'バイーア',
    abbr: TimezoneAbbr(
      standard: '-03',
    ),
    hasDst: false,
  ),
  'America/Sao_Paulo': TimezoneInfo(
    regionEn: 'Brazil (southeast: GO, DF, MG, ES, RJ, SP, PR, SC, RS)',
    regionJa: 'ブラジル (南東部: GO, DF, MG, ES, RJ, SP, PR, SC, RS)',
    abbr: TimezoneAbbr(
      standard: '-03',
    ),
    hasDst: false,
  ),
  'America/Campo_Grande': TimezoneInfo(
    regionEn: 'Mato Grosso do Sul',
    regionJa: 'マットグロッソ・ド・スル',
    abbr: TimezoneAbbr(
      standard: '-04',
    ),
    hasDst: false,
  ),
  'America/Cuiaba': TimezoneInfo(
    regionEn: 'Mato Grosso',
    regionJa: 'マットグロッソ',
    abbr: TimezoneAbbr(
      standard: '-04',
    ),
    hasDst: false,
  ),
  'America/Santarem': TimezoneInfo(
    regionEn: 'Para (west)',
    regionJa: 'パラー (西部)',
    abbr: TimezoneAbbr(
      standard: '-03',
    ),
    hasDst: false,
  ),
  'America/Porto_Velho': TimezoneInfo(
    regionEn: 'Rondonia',
    regionJa: 'ロンドニア',
    abbr: TimezoneAbbr(
      standard: '-04',
    ),
    hasDst: false,
  ),
  'America/Boa_Vista': TimezoneInfo(
    regionEn: 'Roraima',
    regionJa: 'ロライマ',
    abbr: TimezoneAbbr(
      standard: '-04',
    ),
    hasDst: false,
  ),
  'America/Manaus': TimezoneInfo(
    regionEn: 'Amazonas (east)',
    regionJa: 'アマゾナス (東部)',
    abbr: TimezoneAbbr(
      standard: '-04',
    ),
    hasDst: false,
  ),
  'America/Eirunepe': TimezoneInfo(
    regionEn: 'Amazonas (west)',
    regionJa: 'アマゾナス (西部)',
    abbr: TimezoneAbbr(
      standard: '-05',
    ),
    hasDst: false,
  ),
  'America/Rio_Branco': TimezoneInfo(
    regionEn: 'Acre',
    regionJa: 'アクレ',
    abbr: TimezoneAbbr(
      standard: '-05',
    ),
    hasDst: false,
  ),
  'America/Nassau': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'EST',
      standardEn: 'Eastern Standard Time',
      standardJa: '東部標準時',
      daylight: 'EDT',
      daylightEn: 'Eastern Daylight Time',
      daylightJa: '東部夏時間',
    ),
    hasDst: true,
  ),
  'Asia/Thimphu': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+06',
    ),
    hasDst: false,
  ),
  'Africa/Gaborone': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CAT',
      standardEn: 'Central Africa Time',
      standardJa: '中央アフリカ時間',
    ),
    hasDst: false,
  ),
  'Europe/Minsk': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+03',
    ),
    hasDst: false,
  ),
  'America/Belize': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CST',
      standardEn: 'Central Standard Time',
      standardJa: '中部標準時',
    ),
    hasDst: false,
  ),
  'America/St_Johns': TimezoneInfo(
    regionEn: 'Newfoundland, Labrador (SE)',
    regionJa: 'ニューファンドランド、ラブラドール (南東部)',
    abbr: TimezoneAbbr(
      standard: 'NST',
      daylight: 'NDT',
    ),
    hasDst: true,
  ),
  'America/Halifax': TimezoneInfo(
    regionEn: 'Atlantic - NS (most areas), PE',
    regionJa: '大西洋 - NS (大部分)、PE',
    abbr: TimezoneAbbr(
      standard: 'AST',
      standardEn: 'Atlantic Standard Time',
      standardJa: '大西洋標準時',
      daylight: 'ADT',
      daylightEn: 'Atlantic Daylight Time',
      daylightJa: '大西洋夏時間',
    ),
    hasDst: true,
  ),
  'America/Glace_Bay': TimezoneInfo(
    regionEn: 'Atlantic - NS (Cape Breton)',
    regionJa: '大西洋 - NS (ケープブレトン)',
    abbr: TimezoneAbbr(
      standard: 'AST',
      standardEn: 'Atlantic Standard Time',
      standardJa: '大西洋標準時',
      daylight: 'ADT',
      daylightEn: 'Atlantic Daylight Time',
      daylightJa: '大西洋夏時間',
    ),
    hasDst: true,
  ),
  'America/Moncton': TimezoneInfo(
    regionEn: 'Atlantic - New Brunswick',
    regionJa: '大西洋 - ニューブランズウィック',
    abbr: TimezoneAbbr(
      standard: 'AST',
      standardEn: 'Atlantic Standard Time',
      standardJa: '大西洋標準時',
      daylight: 'ADT',
      daylightEn: 'Atlantic Daylight Time',
      daylightJa: '大西洋夏時間',
    ),
    hasDst: true,
  ),
  'America/Goose_Bay': TimezoneInfo(
    regionEn: 'Atlantic - Labrador (most areas)',
    regionJa: '大西洋 - ラブラドール (大部分)',
    abbr: TimezoneAbbr(
      standard: 'AST',
      standardEn: 'Atlantic Standard Time',
      standardJa: '大西洋標準時',
      daylight: 'ADT',
      daylightEn: 'Atlantic Daylight Time',
      daylightJa: '大西洋夏時間',
    ),
    hasDst: true,
  ),
  'America/Blanc-Sablon': TimezoneInfo(
    regionEn: 'AST - QC (Lower North Shore)',
    regionJa: '大西洋標準時 - QC (ローワーノースショア)',
    abbr: TimezoneAbbr(
      standard: 'AST',
      standardEn: 'Atlantic Standard Time',
      standardJa: '大西洋標準時',
    ),
    hasDst: false,
  ),
  'America/Toronto': TimezoneInfo(
    regionEn: 'Eastern - ON & QC (most areas)',
    regionJa: '東部 - ON & QC (大部分)',
    abbr: TimezoneAbbr(
      standard: 'EST',
      standardEn: 'Eastern Standard Time',
      standardJa: '東部標準時',
      daylight: 'EDT',
      daylightEn: 'Eastern Daylight Time',
      daylightJa: '東部夏時間',
    ),
    hasDst: true,
  ),
  'America/Iqaluit': TimezoneInfo(
    regionEn: 'Eastern - NU (most areas)',
    regionJa: '東部 - NU (大部分)',
    abbr: TimezoneAbbr(
      standard: 'EST',
      standardEn: 'Eastern Standard Time',
      standardJa: '東部標準時',
      daylight: 'EDT',
      daylightEn: 'Eastern Daylight Time',
      daylightJa: '東部夏時間',
    ),
    hasDst: true,
  ),
  'America/Atikokan': TimezoneInfo(
    regionEn: 'EST - ON (Atikokan), NU (Coral H)',
    regionJa: '東部標準時 - ON (アティコカン)、NU (コーラルハーバー)',
    abbr: TimezoneAbbr(
      standard: 'EST',
      standardEn: 'Eastern Standard Time',
      standardJa: '東部標準時',
    ),
    hasDst: false,
  ),
  'America/Winnipeg': TimezoneInfo(
    regionEn: 'Central - ON (west), Manitoba',
    regionJa: '中部 - ON (西部)、マニトバ',
    abbr: TimezoneAbbr(
      standard: 'CST',
      standardEn: 'Central Standard Time',
      standardJa: '中部標準時',
      daylight: 'CDT',
      daylightEn: 'Central Daylight Time',
      daylightJa: '中部夏時間',
    ),
    hasDst: true,
  ),
  'America/Resolute': TimezoneInfo(
    regionEn: 'Central - NU (Resolute)',
    regionJa: '中部 - NU (レゾリュート)',
    abbr: TimezoneAbbr(
      standard: 'CST',
      standardEn: 'Central Standard Time',
      standardJa: '中部標準時',
      daylight: 'CDT',
      daylightEn: 'Central Daylight Time',
      daylightJa: '中部夏時間',
    ),
    hasDst: true,
  ),
  'America/Rankin_Inlet': TimezoneInfo(
    regionEn: 'Central - NU (central)',
    regionJa: '中部 - NU (中央部)',
    abbr: TimezoneAbbr(
      standard: 'CST',
      standardEn: 'Central Standard Time',
      standardJa: '中部標準時',
      daylight: 'CDT',
      daylightEn: 'Central Daylight Time',
      daylightJa: '中部夏時間',
    ),
    hasDst: true,
  ),
  'America/Regina': TimezoneInfo(
    regionEn: 'CST - SK (most areas)',
    regionJa: '中部標準時 - SK (大部分)',
    abbr: TimezoneAbbr(
      standard: 'CST',
      standardEn: 'Central Standard Time',
      standardJa: '中部標準時',
    ),
    hasDst: false,
  ),
  'America/Swift_Current': TimezoneInfo(
    regionEn: 'CST - SK (midwest)',
    regionJa: '中部標準時 - SK (中西部)',
    abbr: TimezoneAbbr(
      standard: 'CST',
      standardEn: 'Central Standard Time',
      standardJa: '中部標準時',
    ),
    hasDst: false,
  ),
  'America/Edmonton': TimezoneInfo(
    regionEn: 'Mountain - AB, BC(E), NT(E), SK(W)',
    regionJa: '山岳部 - AB、BC (東部)、NT (東部)、SK (西部)',
    abbr: TimezoneAbbr(
      standard: 'MST',
      standardEn: 'Mountain Standard Time',
      standardJa: '山岳部標準時',
      daylight: 'MDT',
      daylightEn: 'Mountain Daylight Time',
      daylightJa: '山岳部夏時間',
    ),
    hasDst: true,
  ),
  'America/Cambridge_Bay': TimezoneInfo(
    regionEn: 'Mountain - NU (west)',
    regionJa: '山岳部 - NU (西部)',
    abbr: TimezoneAbbr(
      standard: 'MST',
      standardEn: 'Mountain Standard Time',
      standardJa: '山岳部標準時',
      daylight: 'MDT',
      daylightEn: 'Mountain Daylight Time',
      daylightJa: '山岳部夏時間',
    ),
    hasDst: true,
  ),
  'America/Inuvik': TimezoneInfo(
    regionEn: 'Mountain - NT (west)',
    regionJa: '山岳部 - NT (西部)',
    abbr: TimezoneAbbr(
      standard: 'MST',
      standardEn: 'Mountain Standard Time',
      standardJa: '山岳部標準時',
      daylight: 'MDT',
      daylightEn: 'Mountain Daylight Time',
      daylightJa: '山岳部夏時間',
    ),
    hasDst: true,
  ),
  'America/Creston': TimezoneInfo(
    regionEn: 'MST - BC (Creston)',
    regionJa: '山岳標準時 - BC (クレストン)',
    abbr: TimezoneAbbr(
      standard: 'MST',
      standardEn: 'Mountain Standard Time',
      standardJa: '山岳部標準時',
    ),
    hasDst: false,
  ),
  'America/Dawson_Creek': TimezoneInfo(
    regionEn: 'MST - BC (Dawson Cr, Ft St John)',
    regionJa: '山岳標準時 - BC (ドーソンクリーク、フォートセントジョン)',
    abbr: TimezoneAbbr(
      standard: 'MST',
      standardEn: 'Mountain Standard Time',
      standardJa: '山岳部標準時',
    ),
    hasDst: false,
  ),
  'America/Fort_Nelson': TimezoneInfo(
    regionEn: 'MST - BC (Ft Nelson)',
    regionJa: '山岳標準時 - BC (フォートネルソン)',
    abbr: TimezoneAbbr(
      standard: 'MST',
      standardEn: 'Mountain Standard Time',
      standardJa: '山岳部標準時',
    ),
    hasDst: false,
  ),
  'America/Whitehorse': TimezoneInfo(
    regionEn: 'MST - Yukon (east)',
    regionJa: '山岳標準時 - ユーコン (東部)',
    abbr: TimezoneAbbr(
      standard: 'MST',
      standardEn: 'Mountain Standard Time',
      standardJa: '山岳部標準時',
    ),
    hasDst: false,
  ),
  'America/Dawson': TimezoneInfo(
    regionEn: 'MST - Yukon (west)',
    regionJa: '山岳標準時 - ユーコン (西部)',
    abbr: TimezoneAbbr(
      standard: 'MST',
      standardEn: 'Mountain Standard Time',
      standardJa: '山岳部標準時',
    ),
    hasDst: false,
  ),
  'America/Vancouver': TimezoneInfo(
    regionEn: 'Pacific - BC (most areas)',
    regionJa: '太平洋 - BC (大部分)',
    abbr: TimezoneAbbr(
      standard: 'PST',
      standardEn: 'Pacific Standard Time',
      standardJa: '太平洋標準時',
      daylight: 'PDT',
      daylightEn: 'Pacific Daylight Time',
      daylightJa: '太平洋夏時間',
    ),
    hasDst: true,
  ),
  'Indian/Cocos': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+0630',
    ),
    hasDst: false,
  ),
  'Africa/Kinshasa': TimezoneInfo(
    regionEn: 'Dem. Rep. of Congo (west)',
    regionJa: 'コンゴ民主共和国 (西部)',
    abbr: TimezoneAbbr(
      standard: 'WAT',
      standardEn: 'West Africa Time',
      standardJa: '西アフリカ時間',
    ),
    hasDst: false,
  ),
  'Africa/Lubumbashi': TimezoneInfo(
    regionEn: 'Dem. Rep. of Congo (east)',
    regionJa: 'コンゴ民主共和国 (東部)',
    abbr: TimezoneAbbr(
      standard: 'CAT',
      standardEn: 'Central Africa Time',
      standardJa: '中央アフリカ時間',
    ),
    hasDst: false,
  ),
  'Africa/Bangui': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'WAT',
      standardEn: 'West Africa Time',
      standardJa: '西アフリカ時間',
    ),
    hasDst: false,
  ),
  'Africa/Brazzaville': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'WAT',
      standardEn: 'West Africa Time',
      standardJa: '西アフリカ時間',
    ),
    hasDst: false,
  ),
  'Europe/Zurich': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CET',
      standardEn: 'Central European Time',
      standardJa: '中央ヨーロッパ時間',
      daylight: 'CEST',
      daylightEn: 'Central European Summer Time',
      daylightJa: '中央ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Africa/Abidjan': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'GMT',
      standardEn: 'Greenwich Mean Time',
      standardJa: 'グリニッジ標準時',
    ),
    hasDst: false,
  ),
  'Pacific/Rarotonga': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '-10',
    ),
    hasDst: false,
  ),
  'America/Santiago': TimezoneInfo(
    regionEn: 'most of Chile',
    regionJa: 'チリ (大部分)',
    abbr: TimezoneAbbr(
      standard: '-04',
      daylight: '-03',
    ),
    hasDst: true,
  ),
  'America/Coyhaique': TimezoneInfo(
    regionEn: 'Aysen Region',
    regionJa: 'アイセン地域',
    abbr: TimezoneAbbr(
      standard: '-03',
    ),
    hasDst: false,
  ),
  'America/Punta_Arenas': TimezoneInfo(
    regionEn: 'Magallanes Region',
    regionJa: 'マガジャネス地域',
    abbr: TimezoneAbbr(
      standard: '-03',
    ),
    hasDst: false,
  ),
  'Pacific/Easter': TimezoneInfo(
    regionEn: 'Easter Island',
    regionJa: 'イースター島',
    abbr: TimezoneAbbr(
      standard: '-06',
      daylight: '-05',
    ),
    hasDst: true,
  ),
  'Africa/Douala': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'WAT',
      standardEn: 'West Africa Time',
      standardJa: '西アフリカ時間',
    ),
    hasDst: false,
  ),
  'Asia/Shanghai': TimezoneInfo(
    regionEn: 'Beijing Time',
    regionJa: '北京時間',
    abbr: TimezoneAbbr(
      standard: 'CST',
      standardEn: 'Central Standard Time',
      standardJa: '中部標準時',
    ),
    hasDst: false,
  ),
  'Asia/Urumqi': TimezoneInfo(
    regionEn: 'Xinjiang Time',
    regionJa: '新疆時間',
    abbr: TimezoneAbbr(
      standard: '+06',
    ),
    hasDst: false,
  ),
  'America/Bogota': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '-05',
    ),
    hasDst: false,
  ),
  'America/Costa_Rica': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CST',
      standardEn: 'Central Standard Time',
      standardJa: '中部標準時',
    ),
    hasDst: false,
  ),
  'America/Havana': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CST',
      standardEn: 'Central Standard Time',
      standardJa: '中部標準時',
      daylight: 'CDT',
      daylightEn: 'Central Daylight Time',
      daylightJa: '中部夏時間',
    ),
    hasDst: true,
  ),
  'Atlantic/Cape_Verde': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '-01',
    ),
    hasDst: false,
  ),
  'America/Curacao': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'AST',
      standardEn: 'Atlantic Standard Time',
      standardJa: '大西洋標準時',
    ),
    hasDst: false,
  ),
  'Indian/Christmas': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+07',
    ),
    hasDst: false,
  ),
  'Asia/Nicosia': TimezoneInfo(
    regionEn: 'most of Cyprus',
    regionJa: 'キプロス (大部分)',
    abbr: TimezoneAbbr(
      standard: 'EET',
      standardEn: 'Eastern European Time',
      standardJa: '東ヨーロッパ時間',
      daylight: 'EEST',
      daylightEn: 'Eastern European Summer Time',
      daylightJa: '東ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Asia/Famagusta': TimezoneInfo(
    regionEn: 'Northern Cyprus',
    regionJa: '北キプロス',
    abbr: TimezoneAbbr(
      standard: 'EET',
      standardEn: 'Eastern European Time',
      standardJa: '東ヨーロッパ時間',
      daylight: 'EEST',
      daylightEn: 'Eastern European Summer Time',
      daylightJa: '東ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Europe/Prague': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CET',
      standardEn: 'Central European Time',
      standardJa: '中央ヨーロッパ時間',
      daylight: 'CEST',
      daylightEn: 'Central European Summer Time',
      daylightJa: '中央ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Europe/Berlin': TimezoneInfo(
    regionEn: 'most of Germany',
    regionJa: 'ドイツ (大部分)',
    abbr: TimezoneAbbr(
      standard: 'CET',
      standardEn: 'Central European Time',
      standardJa: '中央ヨーロッパ時間',
      daylight: 'CEST',
      daylightEn: 'Central European Summer Time',
      daylightJa: '中央ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Europe/Busingen': TimezoneInfo(
    regionEn: 'Busingen',
    regionJa: 'ビュージンゲン',
    abbr: TimezoneAbbr(
      standard: 'CET',
      standardEn: 'Central European Time',
      standardJa: '中央ヨーロッパ時間',
      daylight: 'CEST',
      daylightEn: 'Central European Summer Time',
      daylightJa: '中央ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Africa/Djibouti': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'EAT',
      standardEn: 'East Africa Time',
      standardJa: '東アフリカ時間',
    ),
    hasDst: false,
  ),
  'Europe/Copenhagen': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CET',
      standardEn: 'Central European Time',
      standardJa: '中央ヨーロッパ時間',
      daylight: 'CEST',
      daylightEn: 'Central European Summer Time',
      daylightJa: '中央ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'America/Dominica': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'AST',
      standardEn: 'Atlantic Standard Time',
      standardJa: '大西洋標準時',
    ),
    hasDst: false,
  ),
  'America/Santo_Domingo': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'AST',
      standardEn: 'Atlantic Standard Time',
      standardJa: '大西洋標準時',
    ),
    hasDst: false,
  ),
  'Africa/Algiers': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CET',
      standardEn: 'Central European Time',
      standardJa: '中央ヨーロッパ時間',
    ),
    hasDst: false,
  ),
  'America/Guayaquil': TimezoneInfo(
    regionEn: 'Ecuador (mainland)',
    regionJa: 'エクアドル (本土)',
    abbr: TimezoneAbbr(
      standard: '-05',
    ),
    hasDst: false,
  ),
  'Pacific/Galapagos': TimezoneInfo(
    regionEn: 'Galapagos Islands',
    regionJa: 'ガラパゴス諸島',
    abbr: TimezoneAbbr(
      standard: '-06',
    ),
    hasDst: false,
  ),
  'Europe/Tallinn': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'EET',
      standardEn: 'Eastern European Time',
      standardJa: '東ヨーロッパ時間',
      daylight: 'EEST',
      daylightEn: 'Eastern European Summer Time',
      daylightJa: '東ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Africa/Cairo': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'EET',
      standardEn: 'Eastern European Time',
      standardJa: '東ヨーロッパ時間',
      daylight: 'EEST',
      daylightEn: 'Eastern European Summer Time',
      daylightJa: '東ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Africa/El_Aaiun': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+00',
    ),
    hasDst: false,
    notes: 'Western Sahara: Same as Morocco, clock changes during Ramadan',
  ),
  'Africa/Asmara': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'EAT',
      standardEn: 'East Africa Time',
      standardJa: '東アフリカ時間',
    ),
    hasDst: false,
  ),
  'Europe/Madrid': TimezoneInfo(
    regionEn: 'Spain (mainland)',
    regionJa: 'スペイン (本土)',
    abbr: TimezoneAbbr(
      standard: 'CET',
      standardEn: 'Central European Time',
      standardJa: '中央ヨーロッパ時間',
      daylight: 'CEST',
      daylightEn: 'Central European Summer Time',
      daylightJa: '中央ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Africa/Ceuta': TimezoneInfo(
    regionEn: 'Ceuta, Melilla',
    regionJa: 'セウタ、メリリャ',
    abbr: TimezoneAbbr(
      standard: 'CET',
      standardEn: 'Central European Time',
      standardJa: '中央ヨーロッパ時間',
      daylight: 'CEST',
      daylightEn: 'Central European Summer Time',
      daylightJa: '中央ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Atlantic/Canary': TimezoneInfo(
    regionEn: 'Canary Islands',
    regionJa: 'カナリア諸島',
    abbr: TimezoneAbbr(
      standard: 'WET',
      standardEn: 'Western European Time',
      standardJa: '西ヨーロッパ時間',
      daylight: 'WEST',
      daylightEn: 'Western European Summer Time',
      daylightJa: '西ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Africa/Addis_Ababa': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'EAT',
      standardEn: 'East Africa Time',
      standardJa: '東アフリカ時間',
    ),
    hasDst: false,
  ),
  'Europe/Helsinki': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'EET',
      standardEn: 'Eastern European Time',
      standardJa: '東ヨーロッパ時間',
      daylight: 'EEST',
      daylightEn: 'Eastern European Summer Time',
      daylightJa: '東ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Pacific/Fiji': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+12',
    ),
    hasDst: false,
  ),
  'Atlantic/Stanley': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '-03',
    ),
    hasDst: false,
  ),
  'Pacific/Chuuk': TimezoneInfo(
    regionEn: 'Chuuk/Truk, Yap',
    regionJa: 'チューク/トラック、ヤップ',
    abbr: TimezoneAbbr(
      standard: '+10',
    ),
    hasDst: false,
  ),
  'Pacific/Pohnpei': TimezoneInfo(
    regionEn: 'Pohnpei/Ponape',
    regionJa: 'ポンペイ/ポナペ',
    abbr: TimezoneAbbr(
      standard: '+11',
    ),
    hasDst: false,
  ),
  'Pacific/Kosrae': TimezoneInfo(
    regionEn: 'Kosrae',
    regionJa: 'コスラエ',
    abbr: TimezoneAbbr(
      standard: '+11',
    ),
    hasDst: false,
  ),
  'Atlantic/Faroe': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'WET',
      standardEn: 'Western European Time',
      standardJa: '西ヨーロッパ時間',
      daylight: 'WEST',
      daylightEn: 'Western European Summer Time',
      daylightJa: '西ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Europe/Paris': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CET',
      standardEn: 'Central European Time',
      standardJa: '中央ヨーロッパ時間',
      daylight: 'CEST',
      daylightEn: 'Central European Summer Time',
      daylightJa: '中央ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Africa/Libreville': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'WAT',
      standardEn: 'West Africa Time',
      standardJa: '西アフリカ時間',
    ),
    hasDst: false,
  ),
  'Europe/London': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'GMT',
      standardEn: 'Greenwich Mean Time',
      standardJa: 'グリニッジ標準時',
      daylight: 'BST',
      daylightEn: 'British Summer Time',
      daylightJa: '英国夏時間',
    ),
    hasDst: true,
  ),
  'America/Grenada': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'AST',
      standardEn: 'Atlantic Standard Time',
      standardJa: '大西洋標準時',
    ),
    hasDst: false,
  ),
  'Asia/Tbilisi': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+04',
    ),
    hasDst: false,
  ),
  'America/Cayenne': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '-03',
    ),
    hasDst: false,
  ),
  'Europe/Guernsey': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'GMT',
      standardEn: 'Greenwich Mean Time',
      standardJa: 'グリニッジ標準時',
      daylight: 'BST',
      daylightEn: 'British Summer Time',
      daylightJa: '英国夏時間',
    ),
    hasDst: true,
  ),
  'Africa/Accra': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'GMT',
      standardEn: 'Greenwich Mean Time',
      standardJa: 'グリニッジ標準時',
    ),
    hasDst: false,
  ),
  'Europe/Gibraltar': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CET',
      standardEn: 'Central European Time',
      standardJa: '中央ヨーロッパ時間',
      daylight: 'CEST',
      daylightEn: 'Central European Summer Time',
      daylightJa: '中央ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'America/Nuuk': TimezoneInfo(
    regionEn: 'most of Greenland',
    regionJa: 'グリーンランド (大部分)',
    abbr: TimezoneAbbr(
      standard: '-02',
      daylight: '-01',
    ),
    hasDst: true,
  ),
  'America/Danmarkshavn': TimezoneInfo(
    regionEn: 'National Park (east coast)',
    regionJa: '国立公園 (東海岸)',
    abbr: TimezoneAbbr(
      standard: 'GMT',
      standardEn: 'Greenwich Mean Time',
      standardJa: 'グリニッジ標準時',
    ),
    hasDst: false,
  ),
  'America/Scoresbysund': TimezoneInfo(
    regionEn: 'Scoresbysund/Ittoqqortoormiit',
    regionJa: 'スコレスビスン/イトコルトルミート',
    abbr: TimezoneAbbr(
      standard: '-02',
      daylight: '-01',
    ),
    hasDst: true,
  ),
  'America/Thule': TimezoneInfo(
    regionEn: 'Thule/Pituffik',
    regionJa: 'チューレ/ピトゥフィク',
    abbr: TimezoneAbbr(
      standard: 'AST',
      standardEn: 'Atlantic Standard Time',
      standardJa: '大西洋標準時',
      daylight: 'ADT',
      daylightEn: 'Atlantic Daylight Time',
      daylightJa: '大西洋夏時間',
    ),
    hasDst: true,
  ),
  'Africa/Banjul': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'GMT',
      standardEn: 'Greenwich Mean Time',
      standardJa: 'グリニッジ標準時',
    ),
    hasDst: false,
  ),
  'Africa/Conakry': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'GMT',
      standardEn: 'Greenwich Mean Time',
      standardJa: 'グリニッジ標準時',
    ),
    hasDst: false,
  ),
  'America/Guadeloupe': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'AST',
      standardEn: 'Atlantic Standard Time',
      standardJa: '大西洋標準時',
    ),
    hasDst: false,
  ),
  'Africa/Malabo': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'WAT',
      standardEn: 'West Africa Time',
      standardJa: '西アフリカ時間',
    ),
    hasDst: false,
  ),
  'Europe/Athens': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'EET',
      standardEn: 'Eastern European Time',
      standardJa: '東ヨーロッパ時間',
      daylight: 'EEST',
      daylightEn: 'Eastern European Summer Time',
      daylightJa: '東ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Atlantic/South_Georgia': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '-02',
    ),
    hasDst: false,
  ),
  'America/Guatemala': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CST',
      standardEn: 'Central Standard Time',
      standardJa: '中部標準時',
    ),
    hasDst: false,
  ),
  'Pacific/Guam': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'ChST',
    ),
    hasDst: false,
  ),
  'Africa/Bissau': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'GMT',
      standardEn: 'Greenwich Mean Time',
      standardJa: 'グリニッジ標準時',
    ),
    hasDst: false,
  ),
  'America/Guyana': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '-04',
    ),
    hasDst: false,
  ),
  'Asia/Hong_Kong': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'HKT',
      standardEn: 'Hong Kong Time',
      standardJa: '香港時間',
    ),
    hasDst: false,
  ),
  'America/Tegucigalpa': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CST',
      standardEn: 'Central Standard Time',
      standardJa: '中部標準時',
    ),
    hasDst: false,
  ),
  'Europe/Zagreb': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CET',
      standardEn: 'Central European Time',
      standardJa: '中央ヨーロッパ時間',
      daylight: 'CEST',
      daylightEn: 'Central European Summer Time',
      daylightJa: '中央ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'America/Port-au-Prince': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'EST',
      standardEn: 'Eastern Standard Time',
      standardJa: '東部標準時',
      daylight: 'EDT',
      daylightEn: 'Eastern Daylight Time',
      daylightJa: '東部夏時間',
    ),
    hasDst: true,
  ),
  'Europe/Budapest': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CET',
      standardEn: 'Central European Time',
      standardJa: '中央ヨーロッパ時間',
      daylight: 'CEST',
      daylightEn: 'Central European Summer Time',
      daylightJa: '中央ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Asia/Jakarta': TimezoneInfo(
    regionEn: 'Java, Sumatra',
    regionJa: 'ジャワ、スマトラ',
    abbr: TimezoneAbbr(
      standard: 'WIB',
      standardEn: 'Western Indonesian Time',
      standardJa: 'インドネシア西部時間',
    ),
    hasDst: false,
  ),
  'Asia/Pontianak': TimezoneInfo(
    regionEn: 'Borneo (west, central)',
    regionJa: 'ボルネオ (西部、中部)',
    abbr: TimezoneAbbr(
      standard: 'WIB',
      standardEn: 'Western Indonesian Time',
      standardJa: 'インドネシア西部時間',
    ),
    hasDst: false,
  ),
  'Asia/Makassar': TimezoneInfo(
    regionEn: 'Borneo (east, south), Sulawesi/Celebes, Bali, Nusa Tengarra, Timor (west)',
    regionJa: 'ボルネオ (東部、南部)、スラウェシ/セレベス、バリ、ヌサ・トゥンガラ、ティモール (西部)',
    abbr: TimezoneAbbr(
      standard: 'WITA',
      standardEn: 'Central Indonesian Time',
      standardJa: 'インドネシア中部時間',
    ),
    hasDst: false,
  ),
  'Asia/Jayapura': TimezoneInfo(
    regionEn: 'New Guinea (West Papua / Irian Jaya), Malukus/Moluccas',
    regionJa: 'ニューギニア (西パプア/イリアンジャヤ)、マルク諸島/モルッカ諸島',
    abbr: TimezoneAbbr(
      standard: 'WIT',
      standardEn: 'Eastern Indonesian Time',
      standardJa: 'インドネシア東部時間',
    ),
    hasDst: false,
  ),
  'Europe/Dublin': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'GMT',
      standardEn: 'Greenwich Mean Time',
      standardJa: 'グリニッジ標準時',
      daylight: 'IST',
      daylightEn: 'Irish Standard Time',
      daylightJa: 'アイルランド標準時',
    ),
    hasDst: true,
    notes: 'Ireland legally defines IST as standard time, but uses same clock changes as UK',
  ),
  'Asia/Jerusalem': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'IST',
      standardEn: 'Irish Standard Time',
      standardJa: 'アイルランド標準時',
      daylight: 'IDT',
    ),
    hasDst: true,
  ),
  'Europe/Isle_of_Man': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'GMT',
      standardEn: 'Greenwich Mean Time',
      standardJa: 'グリニッジ標準時',
      daylight: 'BST',
      daylightEn: 'British Summer Time',
      daylightJa: '英国夏時間',
    ),
    hasDst: true,
  ),
  'Asia/Kolkata': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'IST',
      standardEn: 'Irish Standard Time',
      standardJa: 'アイルランド標準時',
    ),
    hasDst: false,
  ),
  'Indian/Chagos': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+06',
    ),
    hasDst: false,
  ),
  'Asia/Baghdad': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+03',
    ),
    hasDst: false,
  ),
  'Asia/Tehran': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+0330',
    ),
    hasDst: false,
  ),
  'Atlantic/Reykjavik': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'GMT',
      standardEn: 'Greenwich Mean Time',
      standardJa: 'グリニッジ標準時',
    ),
    hasDst: false,
  ),
  'Europe/Rome': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CET',
      standardEn: 'Central European Time',
      standardJa: '中央ヨーロッパ時間',
      daylight: 'CEST',
      daylightEn: 'Central European Summer Time',
      daylightJa: '中央ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Europe/Jersey': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'GMT',
      standardEn: 'Greenwich Mean Time',
      standardJa: 'グリニッジ標準時',
      daylight: 'BST',
      daylightEn: 'British Summer Time',
      daylightJa: '英国夏時間',
    ),
    hasDst: true,
  ),
  'America/Jamaica': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'EST',
      standardEn: 'Eastern Standard Time',
      standardJa: '東部標準時',
    ),
    hasDst: false,
  ),
  'Asia/Amman': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+03',
    ),
    hasDst: false,
  ),
  'Asia/Tokyo': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'JST',
      standardEn: 'Japan Standard Time',
      standardJa: '日本標準時',
    ),
    hasDst: false,
  ),
  'Africa/Nairobi': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'EAT',
      standardEn: 'East Africa Time',
      standardJa: '東アフリカ時間',
    ),
    hasDst: false,
  ),
  'Asia/Bishkek': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+06',
    ),
    hasDst: false,
  ),
  'Asia/Phnom_Penh': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+07',
    ),
    hasDst: false,
  ),
  'Pacific/Tarawa': TimezoneInfo(
    regionEn: 'Gilbert Islands',
    regionJa: 'ギルバート諸島',
    abbr: TimezoneAbbr(
      standard: '+12',
    ),
    hasDst: false,
  ),
  'Pacific/Kanton': TimezoneInfo(
    regionEn: 'Phoenix Islands',
    regionJa: 'フェニックス諸島',
    abbr: TimezoneAbbr(
      standard: '+13',
    ),
    hasDst: false,
  ),
  'Pacific/Kiritimati': TimezoneInfo(
    regionEn: 'Line Islands',
    regionJa: 'ライン諸島',
    abbr: TimezoneAbbr(
      standard: '+14',
    ),
    hasDst: false,
  ),
  'Indian/Comoro': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'EAT',
      standardEn: 'East Africa Time',
      standardJa: '東アフリカ時間',
    ),
    hasDst: false,
  ),
  'America/St_Kitts': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'AST',
      standardEn: 'Atlantic Standard Time',
      standardJa: '大西洋標準時',
    ),
    hasDst: false,
  ),
  'Asia/Pyongyang': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'KST',
      standardEn: 'Korea Standard Time',
      standardJa: '韓国標準時',
    ),
    hasDst: false,
  ),
  'Asia/Seoul': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'KST',
      standardEn: 'Korea Standard Time',
      standardJa: '韓国標準時',
    ),
    hasDst: false,
  ),
  'Asia/Kuwait': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+03',
    ),
    hasDst: false,
  ),
  'America/Cayman': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'EST',
      standardEn: 'Eastern Standard Time',
      standardJa: '東部標準時',
    ),
    hasDst: false,
  ),
  'Asia/Almaty': TimezoneInfo(
    regionEn: 'most of Kazakhstan',
    regionJa: 'カザフスタン (大部分)',
    abbr: TimezoneAbbr(
      standard: '+05',
    ),
    hasDst: false,
  ),
  'Asia/Qyzylorda': TimezoneInfo(
    regionEn: 'Qyzylorda/Kyzylorda/Kzyl-Orda',
    regionJa: 'クズロルダ',
    abbr: TimezoneAbbr(
      standard: '+05',
    ),
    hasDst: false,
  ),
  'Asia/Qostanay': TimezoneInfo(
    regionEn: 'Qostanay/Kostanay/Kustanay',
    regionJa: 'コスタナイ',
    abbr: TimezoneAbbr(
      standard: '+05',
    ),
    hasDst: false,
  ),
  'Asia/Aqtobe': TimezoneInfo(
    regionEn: 'Aqtobe/Aktobe',
    regionJa: 'アクトベ',
    abbr: TimezoneAbbr(
      standard: '+05',
    ),
    hasDst: false,
  ),
  'Asia/Aqtau': TimezoneInfo(
    regionEn: 'Mangghystau/Mankistau',
    regionJa: 'マンギスタウ',
    abbr: TimezoneAbbr(
      standard: '+05',
    ),
    hasDst: false,
  ),
  'Asia/Atyrau': TimezoneInfo(
    regionEn: 'Atyrau/Atirau/Gur\'yev',
    regionJa: 'アティラウ',
    abbr: TimezoneAbbr(
      standard: '+05',
    ),
    hasDst: false,
  ),
  'Asia/Oral': TimezoneInfo(
    regionEn: 'West Kazakhstan',
    regionJa: '西カザフスタン',
    abbr: TimezoneAbbr(
      standard: '+05',
    ),
    hasDst: false,
  ),
  'Asia/Vientiane': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+07',
    ),
    hasDst: false,
  ),
  'Asia/Beirut': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'EET',
      standardEn: 'Eastern European Time',
      standardJa: '東ヨーロッパ時間',
      daylight: 'EEST',
      daylightEn: 'Eastern European Summer Time',
      daylightJa: '東ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'America/St_Lucia': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'AST',
      standardEn: 'Atlantic Standard Time',
      standardJa: '大西洋標準時',
    ),
    hasDst: false,
  ),
  'Europe/Vaduz': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CET',
      standardEn: 'Central European Time',
      standardJa: '中央ヨーロッパ時間',
      daylight: 'CEST',
      daylightEn: 'Central European Summer Time',
      daylightJa: '中央ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Asia/Colombo': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+0530',
    ),
    hasDst: false,
  ),
  'Africa/Monrovia': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'GMT',
      standardEn: 'Greenwich Mean Time',
      standardJa: 'グリニッジ標準時',
    ),
    hasDst: false,
  ),
  'Africa/Maseru': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'SAST',
      standardEn: 'South Africa Standard Time',
      standardJa: '南アフリカ標準時',
    ),
    hasDst: false,
  ),
  'Europe/Vilnius': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'EET',
      standardEn: 'Eastern European Time',
      standardJa: '東ヨーロッパ時間',
      daylight: 'EEST',
      daylightEn: 'Eastern European Summer Time',
      daylightJa: '東ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Europe/Luxembourg': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CET',
      standardEn: 'Central European Time',
      standardJa: '中央ヨーロッパ時間',
      daylight: 'CEST',
      daylightEn: 'Central European Summer Time',
      daylightJa: '中央ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Europe/Riga': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'EET',
      standardEn: 'Eastern European Time',
      standardJa: '東ヨーロッパ時間',
      daylight: 'EEST',
      daylightEn: 'Eastern European Summer Time',
      daylightJa: '東ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Africa/Tripoli': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'EET',
      standardEn: 'Eastern European Time',
      standardJa: '東ヨーロッパ時間',
    ),
    hasDst: false,
  ),
  'Africa/Casablanca': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+00',
    ),
    hasDst: false,
    notes: 'Clock changes during Ramadan period, not DST',
  ),
  'Europe/Monaco': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CET',
      standardEn: 'Central European Time',
      standardJa: '中央ヨーロッパ時間',
      daylight: 'CEST',
      daylightEn: 'Central European Summer Time',
      daylightJa: '中央ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Europe/Chisinau': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'EET',
      standardEn: 'Eastern European Time',
      standardJa: '東ヨーロッパ時間',
      daylight: 'EEST',
      daylightEn: 'Eastern European Summer Time',
      daylightJa: '東ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Europe/Podgorica': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CET',
      standardEn: 'Central European Time',
      standardJa: '中央ヨーロッパ時間',
      daylight: 'CEST',
      daylightEn: 'Central European Summer Time',
      daylightJa: '中央ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'America/Marigot': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'AST',
      standardEn: 'Atlantic Standard Time',
      standardJa: '大西洋標準時',
    ),
    hasDst: false,
  ),
  'Indian/Antananarivo': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'EAT',
      standardEn: 'East Africa Time',
      standardJa: '東アフリカ時間',
    ),
    hasDst: false,
  ),
  'Pacific/Majuro': TimezoneInfo(
    regionEn: 'most of Marshall Islands',
    regionJa: 'マーシャル諸島 (大部分)',
    abbr: TimezoneAbbr(
      standard: '+12',
    ),
    hasDst: false,
  ),
  'Pacific/Kwajalein': TimezoneInfo(
    regionEn: 'Kwajalein',
    regionJa: 'クェゼリン',
    abbr: TimezoneAbbr(
      standard: '+12',
    ),
    hasDst: false,
  ),
  'Europe/Skopje': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CET',
      standardEn: 'Central European Time',
      standardJa: '中央ヨーロッパ時間',
      daylight: 'CEST',
      daylightEn: 'Central European Summer Time',
      daylightJa: '中央ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Africa/Bamako': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'GMT',
      standardEn: 'Greenwich Mean Time',
      standardJa: 'グリニッジ標準時',
    ),
    hasDst: false,
  ),
  'Asia/Yangon': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+0630',
    ),
    hasDst: false,
  ),
  'Asia/Ulaanbaatar': TimezoneInfo(
    regionEn: 'most of Mongolia',
    regionJa: 'モンゴル (大部分)',
    abbr: TimezoneAbbr(
      standard: '+08',
    ),
    hasDst: false,
  ),
  'Asia/Hovd': TimezoneInfo(
    regionEn: 'Bayan-Olgii, Hovd, Uvs',
    regionJa: 'バヤン・ウルギー、ホブド、ウブス',
    abbr: TimezoneAbbr(
      standard: '+07',
    ),
    hasDst: false,
  ),
  'Asia/Macau': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CST',
      standardEn: 'Central Standard Time',
      standardJa: '中部標準時',
    ),
    hasDst: false,
  ),
  'Pacific/Saipan': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'ChST',
    ),
    hasDst: false,
  ),
  'America/Martinique': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'AST',
      standardEn: 'Atlantic Standard Time',
      standardJa: '大西洋標準時',
    ),
    hasDst: false,
  ),
  'Africa/Nouakchott': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'GMT',
      standardEn: 'Greenwich Mean Time',
      standardJa: 'グリニッジ標準時',
    ),
    hasDst: false,
  ),
  'America/Montserrat': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'AST',
      standardEn: 'Atlantic Standard Time',
      standardJa: '大西洋標準時',
    ),
    hasDst: false,
  ),
  'Europe/Malta': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CET',
      standardEn: 'Central European Time',
      standardJa: '中央ヨーロッパ時間',
      daylight: 'CEST',
      daylightEn: 'Central European Summer Time',
      daylightJa: '中央ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Indian/Mauritius': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+04',
    ),
    hasDst: false,
  ),
  'Indian/Maldives': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+05',
    ),
    hasDst: false,
  ),
  'Africa/Blantyre': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CAT',
      standardEn: 'Central Africa Time',
      standardJa: '中央アフリカ時間',
    ),
    hasDst: false,
  ),
  'America/Mexico_City': TimezoneInfo(
    regionEn: 'Central Mexico',
    regionJa: 'メキシコ中部',
    abbr: TimezoneAbbr(
      standard: 'CST',
      standardEn: 'Central Standard Time',
      standardJa: '中部標準時',
    ),
    hasDst: false,
  ),
  'America/Cancun': TimezoneInfo(
    regionEn: 'Quintana Roo',
    regionJa: 'キンタナ・ロー',
    abbr: TimezoneAbbr(
      standard: 'EST',
      standardEn: 'Eastern Standard Time',
      standardJa: '東部標準時',
    ),
    hasDst: false,
  ),
  'America/Merida': TimezoneInfo(
    regionEn: 'Campeche, Yucatan',
    regionJa: 'カンペチェ、ユカタン',
    abbr: TimezoneAbbr(
      standard: 'CST',
      standardEn: 'Central Standard Time',
      standardJa: '中部標準時',
    ),
    hasDst: false,
  ),
  'America/Monterrey': TimezoneInfo(
    regionEn: 'Durango; Coahuila, Nuevo Leon, Tamaulipas (most areas)',
    regionJa: 'ドゥランゴ、コアウイラ、ヌエボ・レオン、タマウリパス (大部分)',
    abbr: TimezoneAbbr(
      standard: 'CST',
      standardEn: 'Central Standard Time',
      standardJa: '中部標準時',
    ),
    hasDst: false,
  ),
  'America/Matamoros': TimezoneInfo(
    regionEn: 'Coahuila, Nuevo Leon, Tamaulipas (US border)',
    regionJa: 'コアウイラ、ヌエボ・レオン、タマウリパス (米国国境)',
    abbr: TimezoneAbbr(
      standard: 'CST',
      standardEn: 'Central Standard Time',
      standardJa: '中部標準時',
      daylight: 'CDT',
      daylightEn: 'Central Daylight Time',
      daylightJa: '中部夏時間',
    ),
    hasDst: true,
  ),
  'America/Chihuahua': TimezoneInfo(
    regionEn: 'Chihuahua (most areas)',
    regionJa: 'チワワ (大部分)',
    abbr: TimezoneAbbr(
      standard: 'CST',
      standardEn: 'Central Standard Time',
      standardJa: '中部標準時',
    ),
    hasDst: false,
  ),
  'America/Ciudad_Juarez': TimezoneInfo(
    regionEn: 'Chihuahua (US border - west)',
    regionJa: 'チワワ (米国国境 - 西部)',
    abbr: TimezoneAbbr(
      standard: 'MST',
      standardEn: 'Mountain Standard Time',
      standardJa: '山岳部標準時',
      daylight: 'MDT',
      daylightEn: 'Mountain Daylight Time',
      daylightJa: '山岳部夏時間',
    ),
    hasDst: true,
  ),
  'America/Ojinaga': TimezoneInfo(
    regionEn: 'Chihuahua (US border - east)',
    regionJa: 'チワワ (米国国境 - 東部)',
    abbr: TimezoneAbbr(
      standard: 'CST',
      standardEn: 'Central Standard Time',
      standardJa: '中部標準時',
      daylight: 'CDT',
      daylightEn: 'Central Daylight Time',
      daylightJa: '中部夏時間',
    ),
    hasDst: true,
  ),
  'America/Mazatlan': TimezoneInfo(
    regionEn: 'Baja California Sur, Nayarit (most areas), Sinaloa',
    regionJa: 'バハ・カリフォルニア・スル、ナヤリット (大部分)、シナロア',
    abbr: TimezoneAbbr(
      standard: 'MST',
      standardEn: 'Mountain Standard Time',
      standardJa: '山岳部標準時',
    ),
    hasDst: false,
  ),
  'America/Bahia_Banderas': TimezoneInfo(
    regionEn: 'Bahia de Banderas',
    regionJa: 'バイア・デ・バンデラス',
    abbr: TimezoneAbbr(
      standard: 'CST',
      standardEn: 'Central Standard Time',
      standardJa: '中部標準時',
    ),
    hasDst: false,
  ),
  'America/Hermosillo': TimezoneInfo(
    regionEn: 'Sonora',
    regionJa: 'ソノラ',
    abbr: TimezoneAbbr(
      standard: 'MST',
      standardEn: 'Mountain Standard Time',
      standardJa: '山岳部標準時',
    ),
    hasDst: false,
  ),
  'America/Tijuana': TimezoneInfo(
    regionEn: 'Baja California',
    regionJa: 'バハ・カリフォルニア',
    abbr: TimezoneAbbr(
      standard: 'PST',
      standardEn: 'Pacific Standard Time',
      standardJa: '太平洋標準時',
      daylight: 'PDT',
      daylightEn: 'Pacific Daylight Time',
      daylightJa: '太平洋夏時間',
    ),
    hasDst: true,
  ),
  'Asia/Kuala_Lumpur': TimezoneInfo(
    regionEn: 'Malaysia (peninsula)',
    regionJa: 'マレーシア (半島部)',
    abbr: TimezoneAbbr(
      standard: '+08',
    ),
    hasDst: false,
  ),
  'Asia/Kuching': TimezoneInfo(
    regionEn: 'Sabah, Sarawak',
    regionJa: 'サバ、サラワク',
    abbr: TimezoneAbbr(
      standard: '+08',
    ),
    hasDst: false,
  ),
  'Africa/Maputo': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CAT',
      standardEn: 'Central Africa Time',
      standardJa: '中央アフリカ時間',
    ),
    hasDst: false,
  ),
  'Africa/Windhoek': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CAT',
      standardEn: 'Central Africa Time',
      standardJa: '中央アフリカ時間',
    ),
    hasDst: false,
  ),
  'Pacific/Noumea': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+11',
    ),
    hasDst: false,
  ),
  'Africa/Niamey': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'WAT',
      standardEn: 'West Africa Time',
      standardJa: '西アフリカ時間',
    ),
    hasDst: false,
  ),
  'Pacific/Norfolk': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+11',
      daylight: '+12',
    ),
    hasDst: true,
  ),
  'Africa/Lagos': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'WAT',
      standardEn: 'West Africa Time',
      standardJa: '西アフリカ時間',
    ),
    hasDst: false,
  ),
  'America/Managua': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CST',
      standardEn: 'Central Standard Time',
      standardJa: '中部標準時',
    ),
    hasDst: false,
  ),
  'Europe/Amsterdam': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CET',
      standardEn: 'Central European Time',
      standardJa: '中央ヨーロッパ時間',
      daylight: 'CEST',
      daylightEn: 'Central European Summer Time',
      daylightJa: '中央ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Europe/Oslo': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CET',
      standardEn: 'Central European Time',
      standardJa: '中央ヨーロッパ時間',
      daylight: 'CEST',
      daylightEn: 'Central European Summer Time',
      daylightJa: '中央ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Asia/Kathmandu': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+0545',
    ),
    hasDst: false,
  ),
  'Pacific/Nauru': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+12',
    ),
    hasDst: false,
  ),
  'Pacific/Niue': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '-11',
    ),
    hasDst: false,
  ),
  'Pacific/Auckland': TimezoneInfo(
    regionEn: 'most of New Zealand',
    regionJa: 'ニュージーランド (大部分)',
    abbr: TimezoneAbbr(
      standard: 'NZST',
      standardEn: 'New Zealand Standard Time',
      standardJa: 'ニュージーランド標準時',
      daylight: 'NZDT',
      daylightEn: 'New Zealand Daylight Time',
      daylightJa: 'ニュージーランド夏時間',
    ),
    hasDst: true,
  ),
  'Pacific/Chatham': TimezoneInfo(
    regionEn: 'Chatham Islands',
    regionJa: 'チャタム諸島',
    abbr: TimezoneAbbr(
      standard: '+1245',
      daylight: '+1345',
    ),
    hasDst: true,
  ),
  'Asia/Muscat': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+04',
    ),
    hasDst: false,
  ),
  'America/Panama': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'EST',
      standardEn: 'Eastern Standard Time',
      standardJa: '東部標準時',
    ),
    hasDst: false,
  ),
  'America/Lima': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '-05',
    ),
    hasDst: false,
  ),
  'Pacific/Tahiti': TimezoneInfo(
    regionEn: 'Society Islands',
    regionJa: 'ソシエテ諸島',
    abbr: TimezoneAbbr(
      standard: '-10',
    ),
    hasDst: false,
  ),
  'Pacific/Marquesas': TimezoneInfo(
    regionEn: 'Marquesas Islands',
    regionJa: 'マルキーズ諸島',
    abbr: TimezoneAbbr(
      standard: '-0930',
    ),
    hasDst: false,
  ),
  'Pacific/Gambier': TimezoneInfo(
    regionEn: 'Gambier Islands',
    regionJa: 'ガンビエ諸島',
    abbr: TimezoneAbbr(
      standard: '-09',
    ),
    hasDst: false,
  ),
  'Pacific/Port_Moresby': TimezoneInfo(
    regionEn: 'most of Papua New Guinea',
    regionJa: 'パプアニューギニア (大部分)',
    abbr: TimezoneAbbr(
      standard: '+10',
    ),
    hasDst: false,
  ),
  'Pacific/Bougainville': TimezoneInfo(
    regionEn: 'Bougainville',
    regionJa: 'ブーゲンビル',
    abbr: TimezoneAbbr(
      standard: '+11',
    ),
    hasDst: false,
  ),
  'Asia/Manila': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'PST',
      standardEn: 'Pacific Standard Time',
      standardJa: '太平洋標準時',
    ),
    hasDst: false,
  ),
  'Asia/Karachi': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'PKT',
      standardEn: 'Pakistan Standard Time',
      standardJa: 'パキスタン標準時',
    ),
    hasDst: false,
  ),
  'Europe/Warsaw': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CET',
      standardEn: 'Central European Time',
      standardJa: '中央ヨーロッパ時間',
      daylight: 'CEST',
      daylightEn: 'Central European Summer Time',
      daylightJa: '中央ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'America/Miquelon': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '-03',
      daylight: '-02',
    ),
    hasDst: true,
  ),
  'Pacific/Pitcairn': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '-08',
    ),
    hasDst: false,
  ),
  'America/Puerto_Rico': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'AST',
      standardEn: 'Atlantic Standard Time',
      standardJa: '大西洋標準時',
    ),
    hasDst: false,
  ),
  'Asia/Gaza': TimezoneInfo(
    regionEn: 'Gaza Strip',
    regionJa: 'ガザ地区',
    abbr: TimezoneAbbr(
      standard: 'EET',
      standardEn: 'Eastern European Time',
      standardJa: '東ヨーロッパ時間',
      daylight: 'EEST',
      daylightEn: 'Eastern European Summer Time',
      daylightJa: '東ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Asia/Hebron': TimezoneInfo(
    regionEn: 'West Bank',
    regionJa: 'ヨルダン川西岸',
    abbr: TimezoneAbbr(
      standard: 'EET',
      standardEn: 'Eastern European Time',
      standardJa: '東ヨーロッパ時間',
      daylight: 'EEST',
      daylightEn: 'Eastern European Summer Time',
      daylightJa: '東ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Europe/Lisbon': TimezoneInfo(
    regionEn: 'Portugal (mainland)',
    regionJa: 'ポルトガル (本土)',
    abbr: TimezoneAbbr(
      standard: 'WET',
      standardEn: 'Western European Time',
      standardJa: '西ヨーロッパ時間',
      daylight: 'WEST',
      daylightEn: 'Western European Summer Time',
      daylightJa: '西ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Atlantic/Madeira': TimezoneInfo(
    regionEn: 'Madeira Islands',
    regionJa: 'マデイラ諸島',
    abbr: TimezoneAbbr(
      standard: 'WET',
      standardEn: 'Western European Time',
      standardJa: '西ヨーロッパ時間',
      daylight: 'WEST',
      daylightEn: 'Western European Summer Time',
      daylightJa: '西ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Atlantic/Azores': TimezoneInfo(
    regionEn: 'Azores',
    regionJa: 'アゾレス諸島',
    abbr: TimezoneAbbr(
      standard: '-01',
      daylight: '+00',
    ),
    hasDst: true,
  ),
  'Pacific/Palau': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+09',
    ),
    hasDst: false,
  ),
  'America/Asuncion': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '-03',
    ),
    hasDst: false,
  ),
  'Asia/Qatar': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+03',
    ),
    hasDst: false,
  ),
  'Indian/Reunion': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+04',
    ),
    hasDst: false,
  ),
  'Europe/Bucharest': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'EET',
      standardEn: 'Eastern European Time',
      standardJa: '東ヨーロッパ時間',
      daylight: 'EEST',
      daylightEn: 'Eastern European Summer Time',
      daylightJa: '東ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Europe/Belgrade': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CET',
      standardEn: 'Central European Time',
      standardJa: '中央ヨーロッパ時間',
      daylight: 'CEST',
      daylightEn: 'Central European Summer Time',
      daylightJa: '中央ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Europe/Kaliningrad': TimezoneInfo(
    regionEn: 'MSK-01 - Kaliningrad',
    regionJa: 'MSK-01 - カリーニングラード',
    abbr: TimezoneAbbr(
      standard: 'EET',
      standardEn: 'Eastern European Time',
      standardJa: '東ヨーロッパ時間',
    ),
    hasDst: false,
  ),
  'Europe/Moscow': TimezoneInfo(
    regionEn: 'MSK+00 - Moscow area',
    regionJa: 'MSK+00 - モスクワ地域',
    abbr: TimezoneAbbr(
      standard: 'MSK',
      standardEn: 'Moscow Standard Time',
      standardJa: 'モスクワ標準時',
    ),
    hasDst: false,
  ),
  'Europe/Simferopol': TimezoneInfo(
    regionEn: 'Crimea',
    regionJa: 'クリミア',
    abbr: TimezoneAbbr(
      standard: 'MSK',
      standardEn: 'Moscow Standard Time',
      standardJa: 'モスクワ標準時',
    ),
    hasDst: false,
  ),
  'Europe/Kirov': TimezoneInfo(
    regionEn: 'MSK+00 - Kirov',
    regionJa: 'MSK+00 - キーロフ',
    abbr: TimezoneAbbr(
      standard: 'MSK',
      standardEn: 'Moscow Standard Time',
      standardJa: 'モスクワ標準時',
    ),
    hasDst: false,
  ),
  'Europe/Volgograd': TimezoneInfo(
    regionEn: 'MSK+00 - Volgograd',
    regionJa: 'MSK+00 - ボルゴグラード',
    abbr: TimezoneAbbr(
      standard: 'MSK',
      standardEn: 'Moscow Standard Time',
      standardJa: 'モスクワ標準時',
    ),
    hasDst: false,
  ),
  'Europe/Astrakhan': TimezoneInfo(
    regionEn: 'MSK+01 - Astrakhan',
    regionJa: 'MSK+01 - アストラハン',
    abbr: TimezoneAbbr(
      standard: '+04',
    ),
    hasDst: false,
  ),
  'Europe/Saratov': TimezoneInfo(
    regionEn: 'MSK+01 - Saratov',
    regionJa: 'MSK+01 - サラトフ',
    abbr: TimezoneAbbr(
      standard: '+04',
    ),
    hasDst: false,
  ),
  'Europe/Ulyanovsk': TimezoneInfo(
    regionEn: 'MSK+01 - Ulyanovsk',
    regionJa: 'MSK+01 - ウリヤノフスク',
    abbr: TimezoneAbbr(
      standard: '+04',
    ),
    hasDst: false,
  ),
  'Europe/Samara': TimezoneInfo(
    regionEn: 'MSK+01 - Samara, Udmurtia',
    regionJa: 'MSK+01 - サマラ、ウドムルト',
    abbr: TimezoneAbbr(
      standard: '+04',
    ),
    hasDst: false,
  ),
  'Asia/Yekaterinburg': TimezoneInfo(
    regionEn: 'MSK+02 - Urals',
    regionJa: 'MSK+02 - ウラル',
    abbr: TimezoneAbbr(
      standard: '+05',
    ),
    hasDst: false,
  ),
  'Asia/Omsk': TimezoneInfo(
    regionEn: 'MSK+03 - Omsk',
    regionJa: 'MSK+03 - オムスク',
    abbr: TimezoneAbbr(
      standard: '+06',
    ),
    hasDst: false,
  ),
  'Asia/Novosibirsk': TimezoneInfo(
    regionEn: 'MSK+04 - Novosibirsk',
    regionJa: 'MSK+04 - ノボシビルスク',
    abbr: TimezoneAbbr(
      standard: '+07',
    ),
    hasDst: false,
  ),
  'Asia/Barnaul': TimezoneInfo(
    regionEn: 'MSK+04 - Altai',
    regionJa: 'MSK+04 - アルタイ',
    abbr: TimezoneAbbr(
      standard: '+07',
    ),
    hasDst: false,
  ),
  'Asia/Tomsk': TimezoneInfo(
    regionEn: 'MSK+04 - Tomsk',
    regionJa: 'MSK+04 - トムスク',
    abbr: TimezoneAbbr(
      standard: '+07',
    ),
    hasDst: false,
  ),
  'Asia/Novokuznetsk': TimezoneInfo(
    regionEn: 'MSK+04 - Kemerovo',
    regionJa: 'MSK+04 - ケメロヴォ',
    abbr: TimezoneAbbr(
      standard: '+07',
    ),
    hasDst: false,
  ),
  'Asia/Krasnoyarsk': TimezoneInfo(
    regionEn: 'MSK+04 - Krasnoyarsk area',
    regionJa: 'MSK+04 - クラスノヤルスク地域',
    abbr: TimezoneAbbr(
      standard: '+07',
    ),
    hasDst: false,
  ),
  'Asia/Irkutsk': TimezoneInfo(
    regionEn: 'MSK+05 - Irkutsk, Buryatia',
    regionJa: 'MSK+05 - イルクーツク、ブリヤート',
    abbr: TimezoneAbbr(
      standard: '+08',
    ),
    hasDst: false,
  ),
  'Asia/Chita': TimezoneInfo(
    regionEn: 'MSK+06 - Zabaykalsky',
    regionJa: 'MSK+06 - ザバイカリエ',
    abbr: TimezoneAbbr(
      standard: '+09',
    ),
    hasDst: false,
  ),
  'Asia/Yakutsk': TimezoneInfo(
    regionEn: 'MSK+06 - Lena River',
    regionJa: 'MSK+06 - レナ川',
    abbr: TimezoneAbbr(
      standard: '+09',
    ),
    hasDst: false,
  ),
  'Asia/Khandyga': TimezoneInfo(
    regionEn: 'MSK+06 - Tomponsky, Ust-Maysky',
    regionJa: 'MSK+06 - トンポンスキー、ウスチマヤ',
    abbr: TimezoneAbbr(
      standard: '+09',
    ),
    hasDst: false,
  ),
  'Asia/Vladivostok': TimezoneInfo(
    regionEn: 'MSK+07 - Amur River',
    regionJa: 'MSK+07 - アムール川',
    abbr: TimezoneAbbr(
      standard: '+10',
    ),
    hasDst: false,
  ),
  'Asia/Ust-Nera': TimezoneInfo(
    regionEn: 'MSK+07 - Oymyakonsky',
    regionJa: 'MSK+07 - オイミャコン',
    abbr: TimezoneAbbr(
      standard: '+10',
    ),
    hasDst: false,
  ),
  'Asia/Magadan': TimezoneInfo(
    regionEn: 'MSK+08 - Magadan',
    regionJa: 'MSK+08 - マガダン',
    abbr: TimezoneAbbr(
      standard: '+11',
    ),
    hasDst: false,
  ),
  'Asia/Sakhalin': TimezoneInfo(
    regionEn: 'MSK+08 - Sakhalin Island',
    regionJa: 'MSK+08 - サハリン島',
    abbr: TimezoneAbbr(
      standard: '+11',
    ),
    hasDst: false,
  ),
  'Asia/Srednekolymsk': TimezoneInfo(
    regionEn: 'MSK+08 - Sakha (E), N Kuril Is',
    regionJa: 'MSK+08 - サハ (東部)、北クリル諸島',
    abbr: TimezoneAbbr(
      standard: '+11',
    ),
    hasDst: false,
  ),
  'Asia/Kamchatka': TimezoneInfo(
    regionEn: 'MSK+09 - Kamchatka',
    regionJa: 'MSK+09 - カムチャツカ',
    abbr: TimezoneAbbr(
      standard: '+12',
    ),
    hasDst: false,
  ),
  'Asia/Anadyr': TimezoneInfo(
    regionEn: 'MSK+09 - Bering Sea',
    regionJa: 'MSK+09 - ベーリング海',
    abbr: TimezoneAbbr(
      standard: '+12',
    ),
    hasDst: false,
  ),
  'Africa/Kigali': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CAT',
      standardEn: 'Central Africa Time',
      standardJa: '中央アフリカ時間',
    ),
    hasDst: false,
  ),
  'Asia/Riyadh': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+03',
    ),
    hasDst: false,
  ),
  'Pacific/Guadalcanal': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+11',
    ),
    hasDst: false,
  ),
  'Indian/Mahe': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+04',
    ),
    hasDst: false,
  ),
  'Africa/Khartoum': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CAT',
      standardEn: 'Central Africa Time',
      standardJa: '中央アフリカ時間',
    ),
    hasDst: false,
  ),
  'Europe/Stockholm': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CET',
      standardEn: 'Central European Time',
      standardJa: '中央ヨーロッパ時間',
      daylight: 'CEST',
      daylightEn: 'Central European Summer Time',
      daylightJa: '中央ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Asia/Singapore': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+08',
    ),
    hasDst: false,
  ),
  'Atlantic/St_Helena': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'GMT',
      standardEn: 'Greenwich Mean Time',
      standardJa: 'グリニッジ標準時',
    ),
    hasDst: false,
  ),
  'Europe/Ljubljana': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CET',
      standardEn: 'Central European Time',
      standardJa: '中央ヨーロッパ時間',
      daylight: 'CEST',
      daylightEn: 'Central European Summer Time',
      daylightJa: '中央ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Arctic/Longyearbyen': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CET',
      standardEn: 'Central European Time',
      standardJa: '中央ヨーロッパ時間',
      daylight: 'CEST',
      daylightEn: 'Central European Summer Time',
      daylightJa: '中央ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Europe/Bratislava': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CET',
      standardEn: 'Central European Time',
      standardJa: '中央ヨーロッパ時間',
      daylight: 'CEST',
      daylightEn: 'Central European Summer Time',
      daylightJa: '中央ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Africa/Freetown': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'GMT',
      standardEn: 'Greenwich Mean Time',
      standardJa: 'グリニッジ標準時',
    ),
    hasDst: false,
  ),
  'Europe/San_Marino': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CET',
      standardEn: 'Central European Time',
      standardJa: '中央ヨーロッパ時間',
      daylight: 'CEST',
      daylightEn: 'Central European Summer Time',
      daylightJa: '中央ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Africa/Dakar': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'GMT',
      standardEn: 'Greenwich Mean Time',
      standardJa: 'グリニッジ標準時',
    ),
    hasDst: false,
  ),
  'Africa/Mogadishu': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'EAT',
      standardEn: 'East Africa Time',
      standardJa: '東アフリカ時間',
    ),
    hasDst: false,
  ),
  'America/Paramaribo': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '-03',
    ),
    hasDst: false,
  ),
  'Africa/Juba': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CAT',
      standardEn: 'Central Africa Time',
      standardJa: '中央アフリカ時間',
    ),
    hasDst: false,
  ),
  'Africa/Sao_Tome': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'GMT',
      standardEn: 'Greenwich Mean Time',
      standardJa: 'グリニッジ標準時',
    ),
    hasDst: false,
  ),
  'America/El_Salvador': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CST',
      standardEn: 'Central Standard Time',
      standardJa: '中部標準時',
    ),
    hasDst: false,
  ),
  'America/Lower_Princes': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'AST',
      standardEn: 'Atlantic Standard Time',
      standardJa: '大西洋標準時',
    ),
    hasDst: false,
  ),
  'Asia/Damascus': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+03',
    ),
    hasDst: false,
  ),
  'Africa/Mbabane': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'SAST',
      standardEn: 'South Africa Standard Time',
      standardJa: '南アフリカ標準時',
    ),
    hasDst: false,
  ),
  'America/Grand_Turk': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'EST',
      standardEn: 'Eastern Standard Time',
      standardJa: '東部標準時',
      daylight: 'EDT',
      daylightEn: 'Eastern Daylight Time',
      daylightJa: '東部夏時間',
    ),
    hasDst: true,
  ),
  'Africa/Ndjamena': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'WAT',
      standardEn: 'West Africa Time',
      standardJa: '西アフリカ時間',
    ),
    hasDst: false,
  ),
  'Indian/Kerguelen': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+05',
    ),
    hasDst: false,
  ),
  'Africa/Lome': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'GMT',
      standardEn: 'Greenwich Mean Time',
      standardJa: 'グリニッジ標準時',
    ),
    hasDst: false,
  ),
  'Asia/Bangkok': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+07',
    ),
    hasDst: false,
  ),
  'Asia/Dushanbe': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+05',
    ),
    hasDst: false,
  ),
  'Pacific/Fakaofo': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+13',
    ),
    hasDst: false,
  ),
  'Asia/Dili': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+09',
    ),
    hasDst: false,
  ),
  'Asia/Ashgabat': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+05',
    ),
    hasDst: false,
  ),
  'Africa/Tunis': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CET',
      standardEn: 'Central European Time',
      standardJa: '中央ヨーロッパ時間',
    ),
    hasDst: false,
  ),
  'Pacific/Tongatapu': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+13',
    ),
    hasDst: false,
  ),
  'Europe/Istanbul': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+03',
    ),
    hasDst: false,
  ),
  'America/Port_of_Spain': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'AST',
      standardEn: 'Atlantic Standard Time',
      standardJa: '大西洋標準時',
    ),
    hasDst: false,
  ),
  'Pacific/Funafuti': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+12',
    ),
    hasDst: false,
  ),
  'Asia/Taipei': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CST',
      standardEn: 'Central Standard Time',
      standardJa: '中部標準時',
    ),
    hasDst: false,
  ),
  'Africa/Dar_es_Salaam': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'EAT',
      standardEn: 'East Africa Time',
      standardJa: '東アフリカ時間',
    ),
    hasDst: false,
  ),
  'Europe/Kyiv': TimezoneInfo(
    regionEn: 'most of Ukraine',
    regionJa: 'ウクライナ (大部分)',
    abbr: TimezoneAbbr(
      standard: 'EET',
      standardEn: 'Eastern European Time',
      standardJa: '東ヨーロッパ時間',
      daylight: 'EEST',
      daylightEn: 'Eastern European Summer Time',
      daylightJa: '東ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'Africa/Kampala': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'EAT',
      standardEn: 'East Africa Time',
      standardJa: '東アフリカ時間',
    ),
    hasDst: false,
  ),
  'Pacific/Midway': TimezoneInfo(
    regionEn: 'Midway Islands',
    regionJa: 'ミッドウェー諸島',
    abbr: TimezoneAbbr(
      standard: 'SST',
    ),
    hasDst: false,
  ),
  'Pacific/Wake': TimezoneInfo(
    regionEn: 'Wake Island',
    regionJa: 'ウェーク島',
    abbr: TimezoneAbbr(
      standard: '+12',
    ),
    hasDst: false,
  ),
  'America/New_York': TimezoneInfo(
    regionEn: 'Eastern (most areas)',
    regionJa: '東部 (大部分)',
    abbr: TimezoneAbbr(
      standard: 'EST',
      standardEn: 'Eastern Standard Time',
      standardJa: '東部標準時',
      daylight: 'EDT',
      daylightEn: 'Eastern Daylight Time',
      daylightJa: '東部夏時間',
    ),
    hasDst: true,
  ),
  'America/Detroit': TimezoneInfo(
    regionEn: 'Eastern - MI (most areas)',
    regionJa: '東部 - MI (大部分)',
    abbr: TimezoneAbbr(
      standard: 'EST',
      standardEn: 'Eastern Standard Time',
      standardJa: '東部標準時',
      daylight: 'EDT',
      daylightEn: 'Eastern Daylight Time',
      daylightJa: '東部夏時間',
    ),
    hasDst: true,
  ),
  'America/Kentucky/Louisville': TimezoneInfo(
    regionEn: 'Eastern - KY (Louisville area)',
    regionJa: '東部 - KY (ルイビル地域)',
    abbr: TimezoneAbbr(
      standard: 'EST',
      standardEn: 'Eastern Standard Time',
      standardJa: '東部標準時',
      daylight: 'EDT',
      daylightEn: 'Eastern Daylight Time',
      daylightJa: '東部夏時間',
    ),
    hasDst: true,
  ),
  'America/Kentucky/Monticello': TimezoneInfo(
    regionEn: 'Eastern - KY (Wayne)',
    regionJa: '東部 - KY (ウェイン)',
    abbr: TimezoneAbbr(
      standard: 'EST',
      standardEn: 'Eastern Standard Time',
      standardJa: '東部標準時',
      daylight: 'EDT',
      daylightEn: 'Eastern Daylight Time',
      daylightJa: '東部夏時間',
    ),
    hasDst: true,
  ),
  'America/Indiana/Indianapolis': TimezoneInfo(
    regionEn: 'Eastern - IN (most areas)',
    regionJa: '東部 - IN (大部分)',
    abbr: TimezoneAbbr(
      standard: 'EST',
      standardEn: 'Eastern Standard Time',
      standardJa: '東部標準時',
      daylight: 'EDT',
      daylightEn: 'Eastern Daylight Time',
      daylightJa: '東部夏時間',
    ),
    hasDst: true,
  ),
  'America/Indiana/Vincennes': TimezoneInfo(
    regionEn: 'Eastern - IN (Da, Du, K, Mn)',
    regionJa: '東部 - IN (Da, Du, K, Mn)',
    abbr: TimezoneAbbr(
      standard: 'EST',
      standardEn: 'Eastern Standard Time',
      standardJa: '東部標準時',
      daylight: 'EDT',
      daylightEn: 'Eastern Daylight Time',
      daylightJa: '東部夏時間',
    ),
    hasDst: true,
  ),
  'America/Indiana/Winamac': TimezoneInfo(
    regionEn: 'Eastern - IN (Pulaski)',
    regionJa: '東部 - IN (プラスキ)',
    abbr: TimezoneAbbr(
      standard: 'EST',
      standardEn: 'Eastern Standard Time',
      standardJa: '東部標準時',
      daylight: 'EDT',
      daylightEn: 'Eastern Daylight Time',
      daylightJa: '東部夏時間',
    ),
    hasDst: true,
  ),
  'America/Indiana/Marengo': TimezoneInfo(
    regionEn: 'Eastern - IN (Crawford)',
    regionJa: '東部 - IN (クロフォード)',
    abbr: TimezoneAbbr(
      standard: 'EST',
      standardEn: 'Eastern Standard Time',
      standardJa: '東部標準時',
      daylight: 'EDT',
      daylightEn: 'Eastern Daylight Time',
      daylightJa: '東部夏時間',
    ),
    hasDst: true,
  ),
  'America/Indiana/Petersburg': TimezoneInfo(
    regionEn: 'Eastern - IN (Pike)',
    regionJa: '東部 - IN (パイク)',
    abbr: TimezoneAbbr(
      standard: 'EST',
      standardEn: 'Eastern Standard Time',
      standardJa: '東部標準時',
      daylight: 'EDT',
      daylightEn: 'Eastern Daylight Time',
      daylightJa: '東部夏時間',
    ),
    hasDst: true,
  ),
  'America/Indiana/Vevay': TimezoneInfo(
    regionEn: 'Eastern - IN (Switzerland)',
    regionJa: '東部 - IN (スイッツァランド)',
    abbr: TimezoneAbbr(
      standard: 'EST',
      standardEn: 'Eastern Standard Time',
      standardJa: '東部標準時',
      daylight: 'EDT',
      daylightEn: 'Eastern Daylight Time',
      daylightJa: '東部夏時間',
    ),
    hasDst: true,
  ),
  'America/Chicago': TimezoneInfo(
    regionEn: 'Central (most areas)',
    regionJa: '中部 (大部分)',
    abbr: TimezoneAbbr(
      standard: 'CST',
      standardEn: 'Central Standard Time',
      standardJa: '中部標準時',
      daylight: 'CDT',
      daylightEn: 'Central Daylight Time',
      daylightJa: '中部夏時間',
    ),
    hasDst: true,
  ),
  'America/Indiana/Tell_City': TimezoneInfo(
    regionEn: 'Central - IN (Perry)',
    regionJa: '中部 - IN (ペリー)',
    abbr: TimezoneAbbr(
      standard: 'CST',
      standardEn: 'Central Standard Time',
      standardJa: '中部標準時',
      daylight: 'CDT',
      daylightEn: 'Central Daylight Time',
      daylightJa: '中部夏時間',
    ),
    hasDst: true,
  ),
  'America/Indiana/Knox': TimezoneInfo(
    regionEn: 'Central - IN (Starke)',
    regionJa: '中部 - IN (スターク)',
    abbr: TimezoneAbbr(
      standard: 'CST',
      standardEn: 'Central Standard Time',
      standardJa: '中部標準時',
      daylight: 'CDT',
      daylightEn: 'Central Daylight Time',
      daylightJa: '中部夏時間',
    ),
    hasDst: true,
  ),
  'America/Menominee': TimezoneInfo(
    regionEn: 'Central - MI (Wisconsin border)',
    regionJa: '中部 - MI (ウィスコンシン州境)',
    abbr: TimezoneAbbr(
      standard: 'CST',
      standardEn: 'Central Standard Time',
      standardJa: '中部標準時',
      daylight: 'CDT',
      daylightEn: 'Central Daylight Time',
      daylightJa: '中部夏時間',
    ),
    hasDst: true,
  ),
  'America/North_Dakota/Center': TimezoneInfo(
    regionEn: 'Central - ND (Oliver)',
    regionJa: '中部 - ND (オリバー)',
    abbr: TimezoneAbbr(
      standard: 'CST',
      standardEn: 'Central Standard Time',
      standardJa: '中部標準時',
      daylight: 'CDT',
      daylightEn: 'Central Daylight Time',
      daylightJa: '中部夏時間',
    ),
    hasDst: true,
  ),
  'America/North_Dakota/New_Salem': TimezoneInfo(
    regionEn: 'Central - ND (Morton rural)',
    regionJa: '中部 - ND (モートン郡部)',
    abbr: TimezoneAbbr(
      standard: 'CST',
      standardEn: 'Central Standard Time',
      standardJa: '中部標準時',
      daylight: 'CDT',
      daylightEn: 'Central Daylight Time',
      daylightJa: '中部夏時間',
    ),
    hasDst: true,
  ),
  'America/North_Dakota/Beulah': TimezoneInfo(
    regionEn: 'Central - ND (Mercer)',
    regionJa: '中部 - ND (マーサー)',
    abbr: TimezoneAbbr(
      standard: 'CST',
      standardEn: 'Central Standard Time',
      standardJa: '中部標準時',
      daylight: 'CDT',
      daylightEn: 'Central Daylight Time',
      daylightJa: '中部夏時間',
    ),
    hasDst: true,
  ),
  'America/Denver': TimezoneInfo(
    regionEn: 'Mountain (most areas)',
    regionJa: '山岳部 (大部分)',
    abbr: TimezoneAbbr(
      standard: 'MST',
      standardEn: 'Mountain Standard Time',
      standardJa: '山岳部標準時',
      daylight: 'MDT',
      daylightEn: 'Mountain Daylight Time',
      daylightJa: '山岳部夏時間',
    ),
    hasDst: true,
  ),
  'America/Boise': TimezoneInfo(
    regionEn: 'Mountain - ID (south), OR (east)',
    regionJa: '山岳部 - ID (南部)、OR (東部)',
    abbr: TimezoneAbbr(
      standard: 'MST',
      standardEn: 'Mountain Standard Time',
      standardJa: '山岳部標準時',
      daylight: 'MDT',
      daylightEn: 'Mountain Daylight Time',
      daylightJa: '山岳部夏時間',
    ),
    hasDst: true,
  ),
  'America/Phoenix': TimezoneInfo(
    regionEn: 'MST - AZ (except Navajo)',
    regionJa: '山岳標準時 - AZ (ナバホ以外)',
    abbr: TimezoneAbbr(
      standard: 'MST',
      standardEn: 'Mountain Standard Time',
      standardJa: '山岳部標準時',
    ),
    hasDst: false,
  ),
  'America/Los_Angeles': TimezoneInfo(
    regionEn: 'Pacific',
    regionJa: '太平洋',
    abbr: TimezoneAbbr(
      standard: 'PST',
      standardEn: 'Pacific Standard Time',
      standardJa: '太平洋標準時',
      daylight: 'PDT',
      daylightEn: 'Pacific Daylight Time',
      daylightJa: '太平洋夏時間',
    ),
    hasDst: true,
  ),
  'America/Anchorage': TimezoneInfo(
    regionEn: 'Alaska (most areas)',
    regionJa: 'アラスカ (大部分)',
    abbr: TimezoneAbbr(
      standard: 'AKST',
      standardEn: 'Alaska Standard Time',
      standardJa: 'アラスカ標準時',
      daylight: 'AKDT',
      daylightEn: 'Alaska Daylight Time',
      daylightJa: 'アラスカ夏時間',
    ),
    hasDst: true,
  ),
  'America/Juneau': TimezoneInfo(
    regionEn: 'Alaska - Juneau area',
    regionJa: 'アラスカ - ジュノー地域',
    abbr: TimezoneAbbr(
      standard: 'AKST',
      standardEn: 'Alaska Standard Time',
      standardJa: 'アラスカ標準時',
      daylight: 'AKDT',
      daylightEn: 'Alaska Daylight Time',
      daylightJa: 'アラスカ夏時間',
    ),
    hasDst: true,
  ),
  'America/Sitka': TimezoneInfo(
    regionEn: 'Alaska - Sitka area',
    regionJa: 'アラスカ - シトカ地域',
    abbr: TimezoneAbbr(
      standard: 'AKST',
      standardEn: 'Alaska Standard Time',
      standardJa: 'アラスカ標準時',
      daylight: 'AKDT',
      daylightEn: 'Alaska Daylight Time',
      daylightJa: 'アラスカ夏時間',
    ),
    hasDst: true,
  ),
  'America/Metlakatla': TimezoneInfo(
    regionEn: 'Alaska - Annette Island',
    regionJa: 'アラスカ - アネット島',
    abbr: TimezoneAbbr(
      standard: 'AKST',
      standardEn: 'Alaska Standard Time',
      standardJa: 'アラスカ標準時',
      daylight: 'AKDT',
      daylightEn: 'Alaska Daylight Time',
      daylightJa: 'アラスカ夏時間',
    ),
    hasDst: true,
  ),
  'America/Yakutat': TimezoneInfo(
    regionEn: 'Alaska - Yakutat',
    regionJa: 'アラスカ - ヤクタット',
    abbr: TimezoneAbbr(
      standard: 'AKST',
      standardEn: 'Alaska Standard Time',
      standardJa: 'アラスカ標準時',
      daylight: 'AKDT',
      daylightEn: 'Alaska Daylight Time',
      daylightJa: 'アラスカ夏時間',
    ),
    hasDst: true,
  ),
  'America/Nome': TimezoneInfo(
    regionEn: 'Alaska (west)',
    regionJa: 'アラスカ (西部)',
    abbr: TimezoneAbbr(
      standard: 'AKST',
      standardEn: 'Alaska Standard Time',
      standardJa: 'アラスカ標準時',
      daylight: 'AKDT',
      daylightEn: 'Alaska Daylight Time',
      daylightJa: 'アラスカ夏時間',
    ),
    hasDst: true,
  ),
  'America/Adak': TimezoneInfo(
    regionEn: 'Alaska - western Aleutians',
    regionJa: 'アラスカ - 西アリューシャン列島',
    abbr: TimezoneAbbr(
      standard: 'HST',
      standardEn: 'Hawaii Standard Time',
      standardJa: 'ハワイ標準時',
      daylight: 'HDT',
    ),
    hasDst: true,
  ),
  'Pacific/Honolulu': TimezoneInfo(
    regionEn: 'Hawaii',
    regionJa: 'ハワイ',
    abbr: TimezoneAbbr(
      standard: 'HST',
      standardEn: 'Hawaii Standard Time',
      standardJa: 'ハワイ標準時',
    ),
    hasDst: false,
  ),
  'America/Montevideo': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '-03',
    ),
    hasDst: false,
  ),
  'Asia/Samarkand': TimezoneInfo(
    regionEn: 'Uzbekistan (west)',
    regionJa: 'ウズベキスタン (西部)',
    abbr: TimezoneAbbr(
      standard: '+05',
    ),
    hasDst: false,
  ),
  'Asia/Tashkent': TimezoneInfo(
    regionEn: 'Uzbekistan (east)',
    regionJa: 'ウズベキスタン (東部)',
    abbr: TimezoneAbbr(
      standard: '+05',
    ),
    hasDst: false,
  ),
  'Europe/Vatican': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CET',
      standardEn: 'Central European Time',
      standardJa: '中央ヨーロッパ時間',
      daylight: 'CEST',
      daylightEn: 'Central European Summer Time',
      daylightJa: '中央ヨーロッパ夏時間',
    ),
    hasDst: true,
  ),
  'America/St_Vincent': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'AST',
      standardEn: 'Atlantic Standard Time',
      standardJa: '大西洋標準時',
    ),
    hasDst: false,
  ),
  'America/Caracas': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '-04',
    ),
    hasDst: false,
  ),
  'America/Tortola': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'AST',
      standardEn: 'Atlantic Standard Time',
      standardJa: '大西洋標準時',
    ),
    hasDst: false,
  ),
  'America/St_Thomas': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'AST',
      standardEn: 'Atlantic Standard Time',
      standardJa: '大西洋標準時',
    ),
    hasDst: false,
  ),
  'Asia/Ho_Chi_Minh': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+07',
    ),
    hasDst: false,
  ),
  'Pacific/Efate': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+11',
    ),
    hasDst: false,
  ),
  'Pacific/Wallis': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+12',
    ),
    hasDst: false,
  ),
  'Pacific/Apia': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+13',
    ),
    hasDst: false,
  ),
  'Asia/Aden': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: '+03',
    ),
    hasDst: false,
  ),
  'Indian/Mayotte': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'EAT',
      standardEn: 'East Africa Time',
      standardJa: '東アフリカ時間',
    ),
    hasDst: false,
  ),
  'Africa/Johannesburg': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'SAST',
      standardEn: 'South Africa Standard Time',
      standardJa: '南アフリカ標準時',
    ),
    hasDst: false,
  ),
  'Africa/Lusaka': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CAT',
      standardEn: 'Central Africa Time',
      standardJa: '中央アフリカ時間',
    ),
    hasDst: false,
  ),
  'Africa/Harare': TimezoneInfo(
    abbr: TimezoneAbbr(
      standard: 'CAT',
      standardEn: 'Central Africa Time',
      standardJa: '中央アフリカ時間',
    ),
    hasDst: false,
  ),
};
