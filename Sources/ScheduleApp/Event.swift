import Foundation

struct Event: Identifiable, Codable, Equatable {
  var id: UUID
  var title: String
  var dayOfWeek: Int // 1 = Monday, ..., 7 = Sunday
  var hour: Int
  var minute: Int
  var type: EventType

  enum EventType: String, Codable, CaseIterable {
    case school = "Школа"
    case tutor = "Репетитор"
    case meeting = "Совещание"
    case other = "Другое"
  }

  var timeString: String {
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "ru_RU")
    formatter.dateFormat = "HH:mm"
    var components = DateComponents()
    components.hour = hour
    components.minute = minute
    guard let date = Calendar.current.date(from: components) else { return "--:--" }
    return formatter.string(from: date)
  }

  var dayName: String {
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "ru_RU")
    formatter.dateFormat = "EEEE"
    var components = DateComponents()
    components.weekday = dayOfWeek
    guard let date = Calendar.current.date(from: components) else { return "" }
    return formatter.string(from: date).capitalized
  }
}