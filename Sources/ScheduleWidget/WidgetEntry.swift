import Foundation
import WidgetKit

struct ScheduleEntry: TimelineEntry {
  let date: Date
  let event: Event?
  let isPlaceholder: Bool
}