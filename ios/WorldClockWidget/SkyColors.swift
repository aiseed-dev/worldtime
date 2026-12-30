import SwiftUI

/// ある場所・ある瞬間の空の色。
///
/// アプリ（lib/core/theme/sky_colors.dart）と同じ計算・同じ色。
/// 変更時は両方を合わせること。
struct SkyColors {
  typealias RGB = SIMD3<Double>

  let top: RGB
  let bottom: RGB
  /// 読み上げ用の呼び名
  let label: String

  static let night = SkyColors(altitude: -90, rising: false)

  init(date: Date, latitude: Double, longitude: Double) {
    let sun = Self.sunPosition(date: date, latitude: latitude, longitude: longitude)
    self.init(altitude: sun.altitude, rising: sun.rising)
  }

  init(altitude: Double, rising: Bool) {
    label = altitude < -6 ? "夜" : altitude > 6 ? "昼" : rising ? "明け方" : "夕方"
    let stops = Self.stops
    guard let upper = stops.firstIndex(where: { altitude <= $0.altitude }) else {
      (top, bottom) = (stops[stops.count - 1].top, stops[stops.count - 1].bottom)
      return
    }
    guard upper > 0 else {
      (top, bottom) = (stops[0].top, stops[0].bottom)
      return
    }
    let low = stops[upper - 1]
    let high = stops[upper]
    let t = (altitude - low.altitude) / (high.altitude - low.altitude)
    top = low.top + (high.top - low.top) * t
    bottom = low.bottom + (high.bottom - low.bottom) * t
  }

  var gradient: LinearGradient {
    LinearGradient(
      colors: [Self.color(top), Self.color(bottom)],
      startPoint: .topLeading, endPoint: .bottomTrailing)
  }

  private static func color(_ rgb: RGB) -> Color {
    Color(red: rgb.x / 255, green: rgb.y / 255, blue: rgb.z / 255)
  }

  private static func rgb(_ hex: Int) -> RGB {
    RGB(Double(hex >> 16 & 0xFF), Double(hex >> 8 & 0xFF), Double(hex & 0xFF))
  }

  private static let stops: [(altitude: Double, top: RGB, bottom: RGB)] = [
    (-18, rgb(0x0B1233), rgb(0x18245A)),
    (-10, rgb(0x141B48), rgb(0x2A2F66)),
    (-5, rgb(0x2A3773), rgb(0x7A4A6E)),
    (0, rgb(0x35589C), rgb(0xA3563F)),
    (6, rgb(0x37619F), rgb(0x8A6A78)),
    (12, rgb(0x1F69AD), rgb(0x2A7AB8)),
    (40, rgb(0x1A64A8), rgb(0x2577B5)),
  ]

  /// 太陽の高度（度）と、これから昇る側（南中より前）かどうか
  static func sunPosition(date: Date, latitude: Double, longitude: Double) -> (
    altitude: Double, rising: Bool
  ) {
    let rad = Double.pi / 180
    // 2000-01-01 12:00 UTC からの日数
    let d = date.timeIntervalSince1970 / 86400 - 10957.5
    let anomaly = (357.529 + 0.98560028 * d) * rad
    let eclipticLongitude =
      (280.459 + 0.98564736 * d + 1.915 * sin(anomaly) + 0.020 * sin(2 * anomaly)) * rad
    let obliquity = (23.439 - 0.00000036 * d) * rad
    let declination = asin(sin(obliquity) * sin(eclipticLongitude))
    let rightAscension = atan2(
      cos(obliquity) * sin(eclipticLongitude), cos(eclipticLongitude))
    let siderealTime = (280.46061837 + 360.98564736629 * d) * rad
    let hourAngle = siderealTime + longitude * rad - rightAscension
    let lat = latitude * rad
    let sine = sin(lat) * sin(declination) + cos(lat) * cos(declination) * cos(hourAngle)
    return (asin(min(1, max(-1, sine))) / rad, sin(hourAngle) < 0)
  }
}
