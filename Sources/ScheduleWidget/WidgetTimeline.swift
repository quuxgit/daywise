import WidgetKit
import SwiftUI

struct ScheduleTimelineProvider: TimelineProvider {
  func placeholder(in context: Context) -> ScheduleEntry {
    ScheduleEntry(date: Date(), family: context.family)
  }

  func getSnapshot(in context: Context, completion: @escaping (ScheduleEntry) -> Void) {
    let entry = createEntry(for: Date(), family: context.family)
    completion(entry)
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<ScheduleEntry>) -> Void) {
    let entry = createEntry(for: Date(), family: context.family)
    let nextUpdate = Calendar.current.date(byAdding: .minute, value: 15, to: Date()) ?? Date()
    let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
    completion(timeline)
  }
  
  private func createEntry(for date: Date, family: WidgetFamily) -> ScheduleEntry {
    let store = EventStore(notificationScheduler: nil)
    
    guard let nextOccurrence = store.currentOrNextOccurrence() else {
      return ScheduleEntry(date: date, family: family)
    }
    
    let category = store.category(for: nextOccurrence.categoryId)
    
    if family == .systemMedium {
      let calendar = Calendar.current
      guard let endOfWeek = calendar.date(byAdding: .day, value: 7, to: date) else {
        return ScheduleEntry(
          date: date,
          occurrence: nextOccurrence,
          category: category,
          family: family
        )
      }
      
      let range = DateInterval(start: date, end: endOfWeek)
      let upcoming = store.occurrences(in: range).filter { $0.occurrenceDate >= date }
      
      let categoriesMap: [UUID: Category] = Dictionary(
        uniqueKeysWithValues: store.categories.map { ($0.id, $0) }
      )
      
      return ScheduleEntry(
        date: date,
        occurrence: nextOccurrence,
        category: category,
        upcomingOccurrences: Array(upcoming.prefix(3)),
        categoriesMap: categoriesMap,
        family: family
      )
    }
    
    return ScheduleEntry(
      date: date,
      occurrence: nextOccurrence,
      category: category,
      family: family
    )
  }
}
