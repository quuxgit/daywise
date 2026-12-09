import SwiftUI

@main
struct ScheduleApp: App {
  @StateObject private var store = EventStore()

  var body: some Scene {
    WindowGroup {
      ContentView()
        .environmentObject(store)
    }
  }
}