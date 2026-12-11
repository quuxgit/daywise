import SwiftUI

struct WeekGridView: View {
  @EnvironmentObject private var store: EventStore
  let startDate: Date
  @State private var selectedOccurrence: EventOccurrence?
  
  private var weekDates: [Date] {
    (0..<7).compactMap { offset in
      Calendar.current.date(byAdding: .day, value: offset, to: startDate)
    }
  }
  
  private var hours: [Int] {
    Array(store.settings.startHour...store.settings.endHour)
  }
  
  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 0) {
        weekHeader
        
        ZStack(alignment: .topLeading) {
          timeGridBackground
          weekEventBlocks
        }
      }
      .padding(.horizontal)
    }
    .sheet(item: $selectedOccurrence) { occurrence in
      EventDetailView(occurrence: occurrence)
    }
  }
  
  private var weekHeader: some View {
    HStack(spacing: 0) {
      Text("")
        .frame(width: 50)
      
      ForEach(weekDates, id: \.self) { date in
        VStack(spacing: 2) {
          Text(dayName(for: date))
            .font(.caption2)
            .foregroundColor(.secondary)
          Text("\(Calendar.current.component(.day, from: date))")
            .font(.caption)
            .fontWeight(.semibold)
        }
        .frame(maxWidth: .infinity)
      }
    }
    .padding(.bottom, 8)
  }
  
  private var timeGridBackground: some View {
    VStack(alignment: .leading, spacing: 0) {
      ForEach(hours, id: \.self) { hour in
        HStack(spacing: 0) {
          Text(String(format: "%02d:00", hour))
            .font(.caption2)
            .foregroundColor(.secondary)
            .frame(width: 50, alignment: .trailing)
          
          HStack(spacing: 0) {
            ForEach(0..<7, id: \.self) { _ in
              Rectangle()
                .fill(Color.gray.opacity(0.1))
                .frame(maxWidth: .infinity)
                .overlay(
                  Rectangle()
                    .stroke(Color.gray.opacity(0.2), lineWidth: 0.5)
                )
            }
          }
        }
        .frame(height: 60)
      }
    }
  }
  
  private var weekEventBlocks: some View {
    ForEach(Array(weekDates.enumerated()), id: \.offset) { dayIndex, date in
      let dayOccurrences = store.occurrencesForDay(date)
      
      ForEach(dayOccurrences) { occurrence in
        if let category = store.category(for: occurrence.categoryId),
           let position = calculatePosition(for: occurrence) {
          
          let columnWidth = (UIScreen.main.bounds.width - 50 - 32) / 7
          
          EventBlockView(occurrence: occurrence, category: category)
            .frame(width: columnWidth - 4, height: position.height)
            .offset(
              x: 50 + CGFloat(dayIndex) * columnWidth + 2,
              y: position.y
            )
            .onTapGesture {
              selectedOccurrence = occurrence
            }
        }
      }
    }
  }
  
  private func calculatePosition(for occurrence: EventOccurrence) -> (y: CGFloat, height: CGFloat)? {
    let calendar = Calendar.current
    let hour = calendar.component(.hour, from: occurrence.occurrenceDate)
    let minute = calendar.component(.minute, from: occurrence.occurrenceDate)
    
    guard hour >= store.settings.startHour && hour <= store.settings.endHour else {
      return nil
    }
    
    let hourOffset = hour - store.settings.startHour
    let y = CGFloat(hourOffset) * 60 + CGFloat(minute)
    let height = CGFloat(occurrence.durationMinutes)
    
    return (y, height)
  }
  
  private func dayName(for date: Date) -> String {
    let formatter = DateFormatter()
    formatter.dateFormat = "EEE"
    return formatter.string(from: date)
  }
}
