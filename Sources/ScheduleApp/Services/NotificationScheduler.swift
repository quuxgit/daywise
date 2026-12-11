import Foundation
import UserNotifications

final class NotificationScheduler {
  private let calendar: Calendar
  private let recurrenceService: RecurrenceService
  private let notificationCenter: UNUserNotificationCenter
  
  private let scheduleHorizonWeeks = 4
  
  init(
    calendar: Calendar = .current,
    recurrenceService: RecurrenceService = RecurrenceService(),
    notificationCenter: UNUserNotificationCenter = .current()
  ) {
    self.calendar = calendar
    self.recurrenceService = recurrenceService
    self.notificationCenter = notificationCenter
  }
  
  func requestAuthorization() async throws {
    try await notificationCenter.requestAuthorization(options: [.alert, .sound, .badge])
  }
  
  func scheduleNotifications(for event: Event) async {
    guard let offsetMinutes = event.reminderOffsetMinutes, offsetMinutes > 0 else {
      return
    }
    
    let now = Date()
    guard let horizonEnd = calendar.date(byAdding: .weekOfYear, value: scheduleHorizonWeeks, to: now) else {
      return
    }
    
    let range = DateInterval(start: now, end: horizonEnd)
    let occurrences = recurrenceService.occurrences(for: event, in: range)
    
    for occurrence in occurrences {
      guard let notificationDate = calendar.date(byAdding: .minute, value: -offsetMinutes, to: occurrence.occurrenceDate),
            notificationDate > now else {
        continue
      }
      
      let content = UNMutableNotificationContent()
      content.title = occurrence.title
      content.body = formatEventTime(occurrence.occurrenceDate)
      content.sound = .default
      
      if let location = occurrence.location {
        content.subtitle = location
      }
      
      let components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: notificationDate)
      let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
      
      let identifier = notificationIdentifier(eventId: event.id, occurrenceDate: occurrence.occurrenceDate)
      let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
      
      try? await notificationCenter.add(request)
    }
  }
  
  func cancelNotifications(for event: Event) {
    let now = Date()
    guard let horizonEnd = calendar.date(byAdding: .weekOfYear, value: scheduleHorizonWeeks, to: now) else {
      return
    }
    
    let range = DateInterval(start: now, end: horizonEnd)
    let occurrences = recurrenceService.occurrences(for: event, in: range)
    
    let identifiers = occurrences.map { notificationIdentifier(eventId: event.id, occurrenceDate: $0.occurrenceDate) }
    notificationCenter.removePendingNotificationRequests(withIdentifiers: identifiers)
  }
  
  func cancelNotification(for eventId: UUID, on occurrenceDate: Date) {
    let identifier = notificationIdentifier(eventId: eventId, occurrenceDate: occurrenceDate)
    notificationCenter.removePendingNotificationRequests(withIdentifiers: [identifier])
  }
  
  func rescheduleAll(events: [Event]) async {
    notificationCenter.removeAllPendingNotificationRequests()
    
    for event in events {
      await scheduleNotifications(for: event)
    }
  }
  
  private func notificationIdentifier(eventId: UUID, occurrenceDate: Date) -> String {
    let timestamp = Int(occurrenceDate.timeIntervalSince1970)
    return "event-\(eventId.uuidString)-\(timestamp)"
  }
  
  private func formatEventTime(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.timeStyle = .short
    return "Starts at \(formatter.string(from: date))"
  }
}
