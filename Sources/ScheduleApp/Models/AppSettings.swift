import Foundation

struct AppSettings: Codable {
  var firstDayOfWeek: Int
  var startHour: Int
  var endHour: Int
  var themeMode: ThemeMode
  var showCurrentEventCard: Bool
  var showProgressBar: Bool
  var showClock: Bool
  var showWeekday: Bool
  var showNextEvent: Bool
  
  enum ThemeMode: String, Codable, CaseIterable {
    case system = "System"
    case light = "Light"
    case dark = "Dark"
  }
  
  static let `default` = AppSettings(
    firstDayOfWeek: 1,
    startHour: 6,
    endHour: 23,
    themeMode: .system,
    showCurrentEventCard: true,
    showProgressBar: true,
    showClock: true,
    showWeekday: true,
    showNextEvent: true
  )
}
