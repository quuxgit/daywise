import Foundation
import WidgetKit

struct ScheduleEntry: TimelineEntry {
  let date: Date
  let occurrence: EventOccurrence?
  let category: Category?
  let upcomingOccurrences: [EventOccurrence]
  let categoriesMap: [UUID: Category]
  let family: WidgetFamily
  
  init(
    date: Date,
    occurrence: EventOccurrence? = nil,
    category: Category? = nil,
    upcomingOccurrences: [EventOccurrence] = [],
    categoriesMap: [UUID: Category] = [:],
    family: WidgetFamily = .systemSmall
  ) {
    self.date = date
    self.occurrence = occurrence
    self.category = category
    self.upcomingOccurrences = upcomingOccurrences
    self.categoriesMap = categoriesMap
    self.family = family
  }
}
