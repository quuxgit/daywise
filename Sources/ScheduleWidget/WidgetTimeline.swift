import WidgetKit
import SwiftUI

struct ScheduleTimelineProvider: TimelineProvider {
  func placeholder(in context: Context) -> ScheduleEntry {
    ScheduleEntry(date: Date(), event: nil, isPlaceholder: true)
  }

  func getSnapshot(in context: Context, completion: @escaping (ScheduleEntry) -> Void) {
    let store = EventStore()
    let entry = ScheduleEntry(date: Date(), event: store.currentOrNextEvent(), isPlaceholder: false)
    completion(entry)
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<ScheduleEntry>) -> Void) {
    let store = EventStore()
    let entry = ScheduleEntry(date: Date(), event: store.currentOrNextEvent(), isPlaceholder: false)
    let timeline = Timeline(entries: [entry], policy: .atEnd)
    completion(timeline)
  }
}