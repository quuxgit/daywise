import Foundation

struct EventOccurrence: Identifiable, Equatable {
  let id: UUID
  let eventId: UUID
  let occurrenceDate: Date
  let title: String
  let durationMinutes: Int
  let categoryId: UUID
  let location: String?
  let notes: String?
  
  var endDate: Date {
    Calendar.current.date(byAdding: .minute, value: durationMinutes, to: occurrenceDate) ?? occurrenceDate
  }
}
