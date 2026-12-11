import Foundation

struct Event: Identifiable, Codable, Equatable {
  var id: UUID
  var title: String
  var startDate: Date
  var durationMinutes: Int
  var categoryId: UUID
  var location: String?
  var notes: String?
  var reminderOffsetMinutes: Int?
  var recurrence: RecurrenceRule
  
  var endDate: Date {
    Calendar.current.date(byAdding: .minute, value: durationMinutes, to: startDate) ?? startDate
  }
}

struct RecurrenceRule: Codable, Equatable {
  var type: RecurrenceType
  var endDate: Date?
  var exceptionDates: Set<Date>
  
  enum RecurrenceType: Codable, Equatable {
    case none
    case weekly(daysOfWeek: Set<Int>)
    case biweekly(daysOfWeek: Set<Int>, anchorDate: Date)
  }
  
  init(type: RecurrenceType = .none, endDate: Date? = nil, exceptionDates: Set<Date> = []) {
    self.type = type
    self.endDate = endDate
    self.exceptionDates = exceptionDates
  }
  
  static var none: RecurrenceRule {
    RecurrenceRule(type: .none)
  }
}

extension RecurrenceRule.RecurrenceType {
  enum CodingKeys: String, CodingKey {
    case typeIdentifier
    case daysOfWeek
    case anchorDate
  }
  
  init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: CodingKeys.self)
    let typeId = try container.decode(String.self, forKey: .typeIdentifier)
    
    switch typeId {
    case "none":
      self = .none
    case "weekly":
      let days = try container.decode(Set<Int>.self, forKey: .daysOfWeek)
      self = .weekly(daysOfWeek: days)
    case "biweekly":
      let days = try container.decode(Set<Int>.self, forKey: .daysOfWeek)
      let anchor = try container.decode(Date.self, forKey: .anchorDate)
      self = .biweekly(daysOfWeek: days, anchorDate: anchor)
    default:
      self = .none
    }
  }
  
  func encode(to encoder: Encoder) throws {
    var container = encoder.container(keyedBy: CodingKeys.self)
    
    switch self {
    case .none:
      try container.encode("none", forKey: .typeIdentifier)
    case .weekly(let days):
      try container.encode("weekly", forKey: .typeIdentifier)
      try container.encode(days, forKey: .daysOfWeek)
    case .biweekly(let days, let anchor):
      try container.encode("biweekly", forKey: .typeIdentifier)
      try container.encode(days, forKey: .daysOfWeek)
      try container.encode(anchor, forKey: .anchorDate)
    }
  }
}
