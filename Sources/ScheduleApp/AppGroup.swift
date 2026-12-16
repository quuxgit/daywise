import Foundation

enum AppGroup {
  static let identifier = "group.daywise.app"
  static let userDefaults = UserDefaults(suiteName: identifier)!
  static let eventsKey = "scheduled_events"
  static let categoriesKey = "categories"
  static let settingsKey = "app_settings"
  static let templatesKey = "lesson_templates"
}
