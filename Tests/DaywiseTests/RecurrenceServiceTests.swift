import XCTest
@testable import Daywise

final class RecurrenceServiceTests: XCTestCase {
  var service: RecurrenceService!
  var calendar: Calendar!
  
  override func setUp() {
    super.setUp()
    calendar = Calendar.current
    service = RecurrenceService(calendar: calendar)
  }
  
  func testBiweeklyOccurrences_NegativeWeeksSinceAnchor() {
    let formatter = DateFormatter()
    formatter.dateFormat = "yyyy-MM-dd HH:mm"
    
    let anchorDate = formatter.date(from: "2024-01-15 10:00")!
    let eventStartDate = formatter.date(from: "2024-01-01 10:00")!
    
    let recurrence = RecurrenceRule(
      type: .biweekly(daysOfWeek: [1], anchorDate: anchorDate),
      endDate: nil,
      exceptionDates: []
    )
    
    let event = Event(
      id: UUID(),
      title: "Test Event",
      startDate: eventStartDate,
      durationMinutes: 60,
      categoryId: UUID(),
      location: nil,
      notes: nil,
      reminderOffsetMinutes: nil,
      recurrence: recurrence
    )
    
    let rangeStart = formatter.date(from: "2024-01-01 00:00")!
    let rangeEnd = formatter.date(from: "2024-01-31 23:59")!
    let dateRange = DateInterval(start: rangeStart, end: rangeEnd)
    
    let occurrences = service.occurrences(for: event, in: dateRange)
    
    let occurrenceDates = occurrences.map { occurrence -> String in
      formatter.string(from: occurrence.occurrenceDate)
    }.sorted()
    
    XCTAssertTrue(occurrenceDates.count > 0, "Should have occurrences")
    
    let weekOfJan1 = calendar.dateComponents([.weekOfYear], from: anchorDate, to: eventStartDate).weekOfYear ?? 0
    let weekOfJan8 = calendar.dateComponents([.weekOfYear], from: anchorDate, to: formatter.date(from: "2024-01-08 10:00")!).weekOfYear ?? 0
    let weekOfJan15 = calendar.dateComponents([.weekOfYear], from: anchorDate, to: formatter.date(from: "2024-01-15 10:00")!).weekOfYear ?? 0
    let weekOfJan22 = calendar.dateComponents([.weekOfYear], from: anchorDate, to: formatter.date(from: "2024-01-22 10:00")!).weekOfYear ?? 0
    let weekOfJan29 = calendar.dateComponents([.weekOfYear], from: anchorDate, to: formatter.date(from: "2024-01-29 10:00")!).weekOfYear ?? 0
    
    let expectedParityJan1 = ((weekOfJan1 % 2) + 2) % 2
    let expectedParityJan8 = ((weekOfJan8 % 2) + 2) % 2
    let expectedParityJan15 = ((weekOfJan15 % 2) + 2) % 2
    let expectedParityJan22 = ((weekOfJan22 % 2) + 2) % 2
    let expectedParityJan29 = ((weekOfJan29 % 2) + 2) % 2
    
    var expectedDates: [String] = []
    if expectedParityJan1 == 0 { expectedDates.append("2024-01-01 10:00") }
    if expectedParityJan8 == 0 { expectedDates.append("2024-01-08 10:00") }
    if expectedParityJan15 == 0 { expectedDates.append("2024-01-15 10:00") }
    if expectedParityJan22 == 0 { expectedDates.append("2024-01-22 10:00") }
    if expectedParityJan29 == 0 { expectedDates.append("2024-01-29 10:00") }
    
    XCTAssertEqual(occurrenceDates, expectedDates, "Biweekly occurrences with negative weeksSinceAnchor should be calculated correctly")
  }
  
  func testBiweeklyOccurrences_PositiveWeeksSinceAnchor() {
    let formatter = DateFormatter()
    formatter.dateFormat = "yyyy-MM-dd HH:mm"
    
    let anchorDate = formatter.date(from: "2024-01-01 10:00")!
    let eventStartDate = formatter.date(from: "2024-01-01 10:00")!
    
    let recurrence = RecurrenceRule(
      type: .biweekly(daysOfWeek: [1], anchorDate: anchorDate),
      endDate: nil,
      exceptionDates: []
    )
    
    let event = Event(
      id: UUID(),
      title: "Test Event",
      startDate: eventStartDate,
      durationMinutes: 60,
      categoryId: UUID(),
      location: nil,
      notes: nil,
      reminderOffsetMinutes: nil,
      recurrence: recurrence
    )
    
    let rangeStart = formatter.date(from: "2024-01-01 00:00")!
    let rangeEnd = formatter.date(from: "2024-01-31 23:59")!
    let dateRange = DateInterval(start: rangeStart, end: rangeEnd)
    
    let occurrences = service.occurrences(for: event, in: dateRange)
    
    let occurrenceDates = occurrences.map { occurrence -> String in
      formatter.string(from: occurrence.occurrenceDate)
    }.sorted()
    
    XCTAssertTrue(occurrenceDates.count > 0, "Should have occurrences")
    
    let weekOfJan1 = calendar.dateComponents([.weekOfYear], from: anchorDate, to: formatter.date(from: "2024-01-01 10:00")!).weekOfYear ?? 0
    let weekOfJan8 = calendar.dateComponents([.weekOfYear], from: anchorDate, to: formatter.date(from: "2024-01-08 10:00")!).weekOfYear ?? 0
    let weekOfJan15 = calendar.dateComponents([.weekOfYear], from: anchorDate, to: formatter.date(from: "2024-01-15 10:00")!).weekOfYear ?? 0
    let weekOfJan22 = calendar.dateComponents([.weekOfYear], from: anchorDate, to: formatter.date(from: "2024-01-22 10:00")!).weekOfYear ?? 0
    let weekOfJan29 = calendar.dateComponents([.weekOfYear], from: anchorDate, to: formatter.date(from: "2024-01-29 10:00")!).weekOfYear ?? 0
    
    let expectedParityJan1 = ((weekOfJan1 % 2) + 2) % 2
    let expectedParityJan8 = ((weekOfJan8 % 2) + 2) % 2
    let expectedParityJan15 = ((weekOfJan15 % 2) + 2) % 2
    let expectedParityJan22 = ((weekOfJan22 % 2) + 2) % 2
    let expectedParityJan29 = ((weekOfJan29 % 2) + 2) % 2
    
    var expectedDates: [String] = []
    if expectedParityJan1 == 0 { expectedDates.append("2024-01-01 10:00") }
    if expectedParityJan8 == 0 { expectedDates.append("2024-01-08 10:00") }
    if expectedParityJan15 == 0 { expectedDates.append("2024-01-15 10:00") }
    if expectedParityJan22 == 0 { expectedDates.append("2024-01-22 10:00") }
    if expectedParityJan29 == 0 { expectedDates.append("2024-01-29 10:00") }
    
    XCTAssertEqual(occurrenceDates, expectedDates, "Biweekly occurrences with positive weeksSinceAnchor should be calculated correctly")
  }
}
