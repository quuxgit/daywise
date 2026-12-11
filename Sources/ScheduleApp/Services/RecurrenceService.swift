import Foundation

final class RecurrenceService {
  private let calendar: Calendar
  
  init(calendar: Calendar = .current) {
    self.calendar = calendar
  }
  
  func occurrences(for event: Event, in dateRange: DateInterval) -> [EventOccurrence] {
    switch event.recurrence.type {
    case .none:
      return singleOccurrence(for: event, in: dateRange)
    case .weekly(let daysOfWeek):
      return weeklyOccurrences(for: event, daysOfWeek: daysOfWeek, in: dateRange)
    case .biweekly(let daysOfWeek, let anchorDate):
      return biweeklyOccurrences(for: event, daysOfWeek: daysOfWeek, anchorDate: anchorDate, in: dateRange)
    }
  }
  
  private func singleOccurrence(for event: Event, in dateRange: DateInterval) -> [EventOccurrence] {
    guard dateRange.contains(event.startDate) else { return [] }
    guard !isException(event.startDate, in: event.recurrence.exceptionDates) else { return [] }
    return [createOccurrence(from: event, at: event.startDate)]
  }
  
  private func weeklyOccurrences(for event: Event, daysOfWeek: Set<Int>, in dateRange: DateInterval) -> [EventOccurrence] {
    var occurrences: [EventOccurrence] = []
    let startComponents = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: event.startDate)
    
    guard let eventTime = calendar.date(from: startComponents) else { return [] }
    
    var currentDate = dateRange.start
    let endDate = min(dateRange.end, event.recurrence.endDate ?? dateRange.end)
    
    while currentDate <= endDate {
      let weekday = calendar.component(.weekday, from: currentDate)
      let isoWeekday = weekday == 1 ? 7 : weekday - 1
      
      if daysOfWeek.contains(isoWeekday) {
        var dateComponents = calendar.dateComponents([.year, .month, .day], from: currentDate)
        dateComponents.hour = startComponents.hour
        dateComponents.minute = startComponents.minute
        
        if let occurrenceDate = calendar.date(from: dateComponents),
           dateRange.contains(occurrenceDate),
           occurrenceDate >= event.startDate,
           !isException(occurrenceDate, in: event.recurrence.exceptionDates) {
          occurrences.append(createOccurrence(from: event, at: occurrenceDate))
        }
      }
      
      currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
    }
    
    return occurrences
  }
  
  private func biweeklyOccurrences(for event: Event, daysOfWeek: Set<Int>, anchorDate: Date, in dateRange: DateInterval) -> [EventOccurrence] {
    var occurrences: [EventOccurrence] = []
    let startComponents = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: event.startDate)
    
    var currentDate = dateRange.start
    let endDate = min(dateRange.end, event.recurrence.endDate ?? dateRange.end)
    
    while currentDate <= endDate {
      let weekday = calendar.component(.weekday, from: currentDate)
      let isoWeekday = weekday == 1 ? 7 : weekday - 1
      
      if daysOfWeek.contains(isoWeekday) {
        let weeksSinceAnchor = calendar.dateComponents([.weekOfYear], from: anchorDate, to: currentDate).weekOfYear ?? 0
        
        if weeksSinceAnchor % 2 == 0 {
          var dateComponents = calendar.dateComponents([.year, .month, .day], from: currentDate)
          dateComponents.hour = startComponents.hour
          dateComponents.minute = startComponents.minute
          
          if let occurrenceDate = calendar.date(from: dateComponents),
             dateRange.contains(occurrenceDate),
             occurrenceDate >= event.startDate,
             !isException(occurrenceDate, in: event.recurrence.exceptionDates) {
            occurrences.append(createOccurrence(from: event, at: occurrenceDate))
          }
        }
      }
      
      currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
    }
    
    return occurrences
  }
  
  private func isException(_ date: Date, in exceptions: Set<Date>) -> Bool {
    let dateComponents = calendar.dateComponents([.year, .month, .day], from: date)
    return exceptions.contains { exceptionDate in
      let exceptionComponents = calendar.dateComponents([.year, .month, .day], from: exceptionDate)
      return dateComponents.year == exceptionComponents.year &&
             dateComponents.month == exceptionComponents.month &&
             dateComponents.day == exceptionComponents.day
    }
  }
  
  private func createOccurrence(from event: Event, at date: Date) -> EventOccurrence {
    EventOccurrence(
      id: UUID(),
      eventId: event.id,
      occurrenceDate: date,
      title: event.title,
      durationMinutes: event.durationMinutes,
      categoryId: event.categoryId,
      location: event.location,
      notes: event.notes
    )
  }
}
