import Foundation

struct WidgetSettings: Codable {
  var showProgress: Bool
  var showNextEvent: Bool
  var showClock: Bool
  var showWeekday: Bool
  
  static let `default` = WidgetSettings(
    showProgress: true,
    showNextEvent: true,
    showClock: true,
    showWeekday: true
  )
}
