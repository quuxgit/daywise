import SwiftUI

struct ScheduleView: View {
  @EnvironmentObject private var store: EventStore
  @State private var selectedView: ViewMode = .week
  @State private var selectedDate = Date()
  @State private var showingAddEvent = false
  
  enum ViewMode: String, CaseIterable {
    case day = "Day"
    case week = "Week"
    case list = "List"
  }
  
  var body: some View {
    NavigationView {
      VStack(spacing: 0) {
        viewModePicker
        
        switch selectedView {
        case .day:
          DayGridView(date: selectedDate)
        case .week:
          WeekGridView(startDate: weekStart(for: selectedDate))
        case .list:
          ListScheduleView(date: selectedDate)
        }
      }
      .navigationTitle("Daywise")
      .toolbar {
        ToolbarItem(placement: .navigationBarLeading) {
          NavigationLink(destination: SettingsView()) {
            Image(systemName: "gear")
          }
        }
        ToolbarItem(placement: .navigationBarTrailing) {
          Button {
            showingAddEvent = true
          } label: {
            Image(systemName: "plus")
          }
        }
      }
      .sheet(isPresented: $showingAddEvent) {
        AddEventView()
      }
    }
  }
  
  private var viewModePicker: some View {
    Picker("View", selection: $selectedView) {
      ForEach(ViewMode.allCases, id: \.self) { mode in
        Text(mode.rawValue).tag(mode)
      }
    }
    .pickerStyle(.segmented)
    .padding()
  }
  
  private func weekStart(for date: Date) -> Date {
    let calendar = Calendar.current
    let weekday = calendar.component(.weekday, from: date)
    let daysToSubtract = (weekday + 7 - store.settings.firstDayOfWeek) % 7
    return calendar.date(byAdding: .day, value: -daysToSubtract, to: date) ?? date
  }
}
