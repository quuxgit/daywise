import SwiftUI

struct DayGridView: View {
  @EnvironmentObject private var store: EventStore
  let date: Date
  @State private var selectedOccurrence: EventOccurrence?
  
  private var occurrences: [EventOccurrence] {
    store.occurrencesForDay(date)
  }
  
  private var hours: [Int] {
    Array(store.settings.startHour...store.settings.endHour)
  }
  
  var body: some View {
    ScrollView {
      ZStack(alignment: .topLeading) {
        timeGrid
        eventBlocks
      }
      .padding(.horizontal)
    }
    .sheet(item: $selectedOccurrence) { occurrence in
      EventDetailView(occurrence: occurrence)
    }
  }
  
  private var timeGrid: some View {
    VStack(alignment: .leading, spacing: 0) {
      ForEach(hours, id: \.self) { hour in
        HStack {
          Text(String(format: "%02d:00", hour))
            .font(.caption)
            .foregroundColor(.secondary)
            .frame(width: 50, alignment: .trailing)
          
          Rectangle()
            .fill(Color.gray.opacity(0.2))
            .frame(height: 1)
        }
        .frame(height: 60)
      }
    }
  }
  
  private var eventBlocks: some View {
    ForEach(occurrences) { occurrence in
      if let category = store.category(for: occurrence.categoryId),
         let position = calculatePosition(for: occurrence) {
        EventBlockView(occurrence: occurrence, category: category)
          .frame(height: position.height)
          .offset(x: 60, y: position.y)
          .onTapGesture {
            selectedOccurrence = occurrence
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
}

struct EventBlockView: View {
  let occurrence: EventOccurrence
  let category: Category
  
  var body: some View {
    VStack(alignment: .leading, spacing: 2) {
      Text(occurrence.title)
        .font(.caption)
        .fontWeight(.semibold)
        .lineLimit(2)
      
      if let location = occurrence.location {
        Text(location)
          .font(.caption2)
          .lineLimit(1)
      }
    }
    .padding(4)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    .background(Color(hex: category.colorHex).opacity(0.3))
    .cornerRadius(4)
    .overlay(
      RoundedRectangle(cornerRadius: 4)
        .strokeBorder(Color(hex: category.colorHex), lineWidth: 2)
    )
  }
}
