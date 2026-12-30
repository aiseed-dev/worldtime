import AppIntents
import SwiftUI
import WidgetKit

// Flutter側（HomeWidgetService）と共有する値。変更時は両方を合わせること。
private let appGroupId = "group.net.timej.worldtime"
private let citiesKey = "widget_cities"
private let widgetKind = "WorldClockWidget"

// MARK: - 都市データ

/// アプリのお気に入り1件。ウィジェット編集画面の選択肢にもなる。
struct CityEntity: AppEntity, Decodable {
  let id: String
  let name: String
  let timezone: String
  let flag: String
  /// アプリのtzdataで計算したUTCオフセットの表 [[開始ミリ秒, オフセット秒], ...]
  var offsets: [[Int64]]?
  /// offsetsの有効期限（ミリ秒）
  var offsetsUntil: Int64?
  /// 空の色の計算に使う（古い版のアプリが保存したデータにはない）
  var latitude: Double?
  var longitude: Double?

  static let typeDisplayRepresentation: TypeDisplayRepresentation = "都市"
  static let defaultQuery = CityQuery()

  var displayRepresentation: DisplayRepresentation {
    DisplayRepresentation(
      title: "\(flag.isEmpty ? name : "\(flag) \(name)")",
      subtitle: "\(timezone)"
    )
  }

  /// 指定時刻のタイムゾーン。
  ///
  /// 端末OSのtzdataが古いとアプリ内の表示とずれるため、表の期間内なら表を使う。
  /// 表がなく端末も知らないIDの場合はnil（Android版と同じ規則）。
  func timeZone(at date: Date) -> TimeZone? {
    let millis = Int64(date.timeIntervalSince1970 * 1000)
    if let offsets, let offsetsUntil, millis < offsetsUntil,
      let current = offsets.last(where: { $0.count == 2 && $0[0] <= millis }),
      let timeZone = TimeZone(secondsFromGMT: Int(current[1]))
    {
      return timeZone
    }
    return TimeZone(identifier: timezone)
  }

  /// 指定時刻の、この都市の空の色。場所がわからなければ夜の色にする
  func sky(at date: Date) -> SkyColors {
    guard let latitude, let longitude else { return .night }
    return SkyColors(date: date, latitude: latitude, longitude: longitude)
  }

  static func loadFavorites() -> [CityEntity] {
    guard
      let json = UserDefaults(suiteName: appGroupId)?.string(forKey: citiesKey),
      let cities = try? JSONDecoder().decode([CityEntity].self, from: Data(json.utf8))
    else { return [] }
    return cities
  }
}

struct CityQuery: EntityQuery {
  func entities(for identifiers: [CityEntity.ID]) async throws -> [CityEntity] {
    CityEntity.loadFavorites().filter { identifiers.contains($0.id) }
  }

  func suggestedEntities() async throws -> [CityEntity] {
    CityEntity.loadFavorites()
  }

  /// 追加直後（未設定）のウィジェットには先頭のお気に入りを表示する
  func defaultResult() async -> CityEntity? {
    CityEntity.loadFavorites().first
  }
}

/// 2つ目の都市の選択肢。初期値だけを2番目のお気に入りに変える。
struct SecondCityOptionsProvider: DynamicOptionsProvider {
  func results() async throws -> [CityEntity] {
    CityEntity.loadFavorites()
  }

  func defaultResult() async -> CityEntity? {
    CityEntity.loadFavorites().dropFirst().first
  }
}

struct SelectCityIntent: WidgetConfigurationIntent {
  static let title: LocalizedStringResource = "都市を選択"
  static let description = IntentDescription("表示する都市を選択します。2つに同じ都市を選ぶと1都市だけを表示します")

  @Parameter(title: "都市1")
  var city: CityEntity?

  @Parameter(title: "都市2", optionsProvider: SecondCityOptionsProvider())
  var secondCity: CityEntity?

  /// 表示する都市（未設定と重複を除く）
  var cities: [CityEntity] {
    guard let city else { return secondCity.map { [$0] } ?? [] }
    guard let secondCity, secondCity.id != city.id else { return [city] }
    return [city, secondCity]
  }
}

// MARK: - タイムライン

struct CityTimeEntry: TimelineEntry {
  let date: Date
  let cities: [CityEntity]
}

struct CityTimeProvider: AppIntentTimelineProvider {
  private static let samples = [
    CityEntity(
      id: "Asia/Tokyo", name: "東京", timezone: "Asia/Tokyo", flag: "🇯🇵",
      latitude: 35.68, longitude: 139.69),
    CityEntity(
      id: "America/New_York", name: "ニューヨーク", timezone: "America/New_York", flag: "🇺🇸",
      latitude: 40.71, longitude: -74.01),
  ]

  func placeholder(in context: Context) -> CityTimeEntry {
    CityTimeEntry(date: Date(), cities: Self.samples)
  }

  func snapshot(for configuration: SelectCityIntent, in context: Context) async -> CityTimeEntry {
    // ギャラリーでは、お気に入りがまだ保存されていなくても見本を表示する
    let cities = configuration.cities
    return CityTimeEntry(
      date: Date(), cities: cities.isEmpty && context.isPreview ? Self.samples : cities)
  }

  func timeline(for configuration: SelectCityIntent, in context: Context) async -> Timeline<
    CityTimeEntry
  > {
    // 更新回数の上限を避けるため、毎分0秒の表示を2時間分まとめて渡す
    let now = Date()
    let minute = Date(
      timeIntervalSinceReferenceDate: (now.timeIntervalSinceReferenceDate / 60).rounded(.down) * 60)
    let entries = (0..<120).map {
      CityTimeEntry(date: minute.addingTimeInterval(Double($0) * 60), cities: configuration.cities)
    }
    return Timeline(entries: entries, policy: .atEnd)
  }
}

// MARK: - 表示

struct WorldClockWidgetView: View {
  let entry: CityTimeEntry

  var body: some View {
    Group {
      if entry.cities.count > 1 {
        VStack(alignment: .leading, spacing: 0) {
          ForEach(entry.cities) { cityRow($0) }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
      } else if let city = entry.cities.first {
        cityView(city)
      } else {
        Text("長押しして「ウィジェットを編集」から都市を選択")
          .font(.caption)
          .multilineTextAlignment(.center)
      }
    }
    // 空の色の上で読めるよう、文字は薄くせず白のままにする
    .foregroundStyle(.white)
    .containerBackground(for: .widget) { background }
  }

  /// 都市ごとの空の色。2都市なら上下に分ける。
  /// 色合いを変える表示やスタンバイでは、iOSが背景を外す。
  @ViewBuilder private var background: some View {
    if entry.cities.isEmpty {
      SkyColors.night.gradient
    } else {
      VStack(spacing: 0) {
        ForEach(entry.cities) { $0.sky(at: entry.date).gradient }
      }
    }
  }

  /// 2都市表示の1都市分
  private func cityRow(_ city: CityEntity) -> some View {
    let timeZone = city.timeZone(at: entry.date)
    return VStack(alignment: .leading, spacing: 0) {
      Text(city.name)
        .font(.caption.weight(.medium))
        .lineLimit(1)
        .minimumScaleFactor(0.7)
      HStack(alignment: .firstTextBaseline, spacing: 6) {
        Text(timeZone.map { format("HH:mm", in: $0) } ?? "--:--")
          .font(.system(size: 32, weight: .regular).monospacedDigit())
        Text(timeZone.map { format("M/d(E)", in: $0) } ?? "")
          .font(.caption2)
      }
      .lineLimit(1)
      .minimumScaleFactor(0.6)
    }
    .frame(maxHeight: .infinity)
    .accessibilityElement(children: .combine)
    .accessibilityValue(city.sky(at: entry.date).label)
  }

  /// 1都市表示
  private func cityView(_ city: CityEntity) -> some View {
    let timeZone = city.timeZone(at: entry.date)
    return VStack(alignment: .leading, spacing: 2) {
      Text(city.name)
        .font(.headline)
        .lineLimit(1)
        .minimumScaleFactor(0.7)
      Spacer(minLength: 0)
      Text(timeZone.map { format("HH:mm", in: $0) } ?? "--:--")
        .font(.system(size: 44, weight: .light).monospacedDigit())
        .lineLimit(1)
        .minimumScaleFactor(0.6)
      Text(timeZone.map { format("M月d日(E)", in: $0) } ?? "")
        .font(.caption)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    .accessibilityElement(children: .combine)
    .accessibilityValue(city.sky(at: entry.date).label)
  }

  private func format(_ pattern: String, in timeZone: TimeZone) -> String {
    let formatter = DateFormatter()
    // 端末の12/24時間設定や暦に左右されないよう固定する
    formatter.calendar = Calendar(identifier: .gregorian)
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.shortWeekdaySymbols = ["日", "月", "火", "水", "木", "金", "土"]
    formatter.timeZone = timeZone
    formatter.dateFormat = pattern
    return formatter.string(from: entry.date)
  }
}

// MARK: - 定義

@main
struct WorldClockWidget: Widget {
  var body: some WidgetConfiguration {
    AppIntentConfiguration(
      kind: widgetKind, intent: SelectCityIntent.self, provider: CityTimeProvider()
    ) { entry in
      WorldClockWidgetView(entry: entry)
    }
    .configurationDisplayName("世界時計")
    .description("お気に入りの都市の現在時刻を表示します")
    .supportedFamilies([.systemSmall])
  }
}
