import SwiftUI
import WidgetKit

@main
struct DaywiseApp: App {
  @StateObject private var store = EventStore()
  @Environment(\.scenePhase) private var scenePhase

  var body: some Scene {
    WindowGroup {
      ScheduleView()
        .environmentObject(store)
        .preferredColorScheme(colorScheme)
        .task {
          await initializeNotifications()
        }
        .onChange(of: scenePhase) { _, newPhase in
          if newPhase == .background {
            WidgetCenter.shared.reloadAllTimelines()
          }
        }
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
  
  private func initializeNotifications() async {
    let hasEventsWithReminders = store.events.contains { $0.reminderOffsetMinutes != nil }
    
    guard hasEventsWithReminders else { return }
    
    try? await store.requestNotificationPermission()
    await store.rescheduleAllNotifications()
  }
}