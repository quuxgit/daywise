import Foundation

struct LessonScheduleTemplate: Codable, Equatable, Identifiable {
  var id: UUID
  var name: String
  var startTime: Date
  var lessonDurationMinutes: Int
  var breaks: [Int]
  var scheduleByDay: [Int: [LessonSlot]]
  var excludeSummerMonths: Bool
  
  struct LessonSlot: Codable, Equatable, Identifiable {
    var id: UUID
    var position: Int
    var title: String
    var location: String?
  }
  
  init(
    id: UUID = UUID(),
    name: String = "My Schedule",
    startTime: Date = Calendar.current.date(from: DateComponents(hour: 8, minute: 0)) ?? Date(),
    lessonDurationMinutes: Int = 45,
    breaks: [Int] = [10, 10, 15, 10, 10, 10],
    scheduleByDay: [Int: [LessonSlot]] = [:],
    excludeSummerMonths: Bool = true
  ) {
    self.id = id
    self.name = name
    self.startTime = startTime
    self.lessonDurationMinutes = lessonDurationMinutes
    self.breaks = breaks
    self.scheduleByDay = scheduleByDay
    self.excludeSummerMonths = excludeSummerMonths
  }
  
  var activeDays: Set<Int> {
    Set(scheduleByDay.keys)
  }
  
  static func preset(shift: Int) -> LessonScheduleTemplate {
    let startHour = shift == 1 ? 8 : 14
    let startTime = Calendar.current.date(from: DateComponents(hour: startHour, minute: 0)) ?? Date()
    
    return LessonScheduleTemplate(
      name: "Shift \(shift) Schedule",
      startTime: startTime,
      lessonDurationMinutes: 45,
      breaks: [10, 10, 15, 10, 10, 10],
      scheduleByDay: [:],
      excludeSummerMonths: true
    )
  }
  
  func calculateLessonTime(position: Int) -> (start: DateComponents, end: DateComponents) {
    let calendar = Calendar.current
    let baseComponents = calendar.dateComponents([.hour, .minute], from: startTime)
    
    var totalMinutes = 0
    for i in 0..<position {
      totalMinutes += lessonDurationMinutes
      if i < breaks.count {
        totalMinutes += breaks[i]
      }
    }
    
    let startHour = (baseComponents.hour ?? 0) + totalMinutes / 60
    let startMinute = (baseComponents.minute ?? 0) + totalMinutes % 60
    
    let adjustedStartHour = startHour + startMinute / 60
    let adjustedStartMinute = startMinute % 60
    
    let endMinutes = totalMinutes + lessonDurationMinutes
    let endHour = (baseComponents.hour ?? 0) + endMinutes / 60
    let endMinute = (baseComponents.minute ?? 0) + endMinutes % 60
    
    let adjustedEndHour = endHour + endMinute / 60
    let adjustedEndMinute = endMinute % 60
    
    return (
      start: DateComponents(hour: adjustedStartHour, minute: adjustedStartMinute),
      end: DateComponents(hour: adjustedEndHour, minute: adjustedEndMinute)
    )
  }
  
  func generateEvents(categoryId: UUID, reminderMinutes: Int?) -> [Event] {
    var events: [Event] = []
    let calendar = Calendar.current
    
    for (dayOfWeek, lessons) in scheduleByDay {
      for lesson in lessons {
        let (start, _) = calculateLessonTime(position: lesson.position)
        
        guard let baseDate = calendar.date(from: start) else { continue }
        
        let recurrence: RecurrenceRule
        if excludeSummerMonths {
          recurrence = RecurrenceRule(
            type: .weekly(daysOfWeek: [dayOfWeek]),
            endDate: nil,
            exceptionDates: generateSummerExceptions()
          )
        } else {
          recurrence = RecurrenceRule(
            type: .weekly(daysOfWeek: [dayOfWeek]),
            endDate: nil,
            exceptionDates: []
          )
        }
        
        let event = Event(
          id: UUID(),
          title: lesson.title,
          startDate: baseDate,
          durationMinutes: lessonDurationMinutes,
          categoryId: categoryId,
          location: lesson.location,
          notes: nil,
          reminderOffsetMinutes: reminderMinutes,
          recurrence: recurrence
        )
        
        events.append(event)
      }
    }
    
    return events
  }
  
  private func generateSummerExceptions() -> Set<Date> {
    var exceptions = Set<Date>()
    let calendar = Calendar.current
    let currentYear = calendar.component(.year, from: Date())
    
    for year in currentYear...(currentYear + 5) {
      for month in 6...8 {
        for day in 1...31 {
          if let date = calendar.date(from: DateComponents(year: year, month: month, day: day)) {
            exceptions.insert(calendar.startOfDay(for: date))
          }
        }
      }
    }
    
    return exceptions
  }
  
  func toJSON() -> String? {
    guard let data = try? JSONEncoder().encode(self),
          let json = String(data: data, encoding: .utf8) else {
      return nil
    }
    return json
  }
  
  static func fromJSON(_ json: String) -> LessonScheduleTemplate? {
    guard let data = json.data(using: .utf8),
          let template = try? JSONDecoder().decode(LessonScheduleTemplate.self, from: data) else {
      return nil
    }
    return template
  }
}
