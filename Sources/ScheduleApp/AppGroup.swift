import Foundation

enum AppGroup {
  static let identifier = "group.schoolschedule.app"
  static let userDefaults = UserDefaults(suiteName: identifier)!
  static let eventsKey = "scheduled_events"
}
