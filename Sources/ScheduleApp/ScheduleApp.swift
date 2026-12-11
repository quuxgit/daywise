import SwiftUI

@main
struct DaywiseApp: App {
  @StateObject private var store = EventStore()

  var body: some Scene {
    WindowGroup {
      ScheduleView()
        .environmentObject(store)
        .preferredColorScheme(colorScheme)
    }
  }
  
  private var colorScheme: ColorScheme? {
    switch store.settings.themeMode {
    case .system:
      return nil
    case .light:
      return .light
    case .dark:
      return .dark
    }
  }
}