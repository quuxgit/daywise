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
      VStack(spacing: 16) {
        if store.settings.showCurrentEventCard, let currentEvent = currentEvent {
          CurrentEventView(
            occurrence: currentEvent,
            category: store.category(for: currentEvent.categoryId),
            now: Date(),
            showProgressBar: store.settings.showProgressBar
          )
        }
        
        ZStack(alignment: .topLeading) {
          timeGrid
          eventBlocks
        }
      }
      .padding(.horizontal)
    }
    .sheet(item: $selectedOccurrence) { occurrence in
      EventDetailView(occurrence: occurrence)
    }
  }
  
  private var currentEvent: EventOccurrence? {
    let now = Date()
    return occurrences.first { occurrence in
      now >= occurrence.occurrenceDate && now <= occurrence.endDate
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
    GeometryReader { geometry in
      let availableWidth = geometry.size.width - 60
      let layoutInfos = OverlapLayoutService.layoutOccurrences(occurrences)
      
      ForEach(layoutInfos, id: \.occurrence.id) { layoutInfo in
        if let category = store.category(for: layoutInfo.occurrence.categoryId),
           let position = calculatePosition(for: layoutInfo.occurrence) {
          
          let columnWidth = availableWidth / CGFloat(layoutInfo.columnCount)
          let xOffset = 60 + CGFloat(layoutInfo.slotIndex) * columnWidth
          
          EventBlockView(occurrence: layoutInfo.occurrence, category: category)
            .frame(width: columnWidth - 2, height: position.height)
            .offset(x: xOffset + 1, y: position.y)
            .onTapGesture {
              selectedOccurrence = layoutInfo.occurrence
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
