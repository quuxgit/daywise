import SwiftUI

struct ListScheduleView: View {
  @EnvironmentObject private var store: EventStore
  let date: Date
  @State private var selectedOccurrence: EventOccurrence?
  
  private var occurrences: [EventOccurrence] {
    let calendar = Calendar.current
    guard let start = calendar.startOfDay(for: date),
          let end = calendar.date(byAdding: .day, value: 7, to: start) else {
      return []
    }
    return store.occurrences(in: DateInterval(start: start, end: end))
  }
  
  private var groupedOccurrences: [(Date, [EventOccurrence])] {
    let calendar = Calendar.current
    let grouped = Dictionary(grouping: occurrences) { occurrence in
      calendar.startOfDay(for: occurrence.occurrenceDate)
    }
    return grouped.sorted { $0.key < $1.key }
  }
  
  var body: some View {
    List {
      ForEach(groupedOccurrences, id: \.0) { date, dayOccurrences in
        Section(header: Text(sectionHeader(for: date))) {
          ForEach(dayOccurrences) { occurrence in
            if let category = store.category(for: occurrence.categoryId) {
              OccurrenceRow(occurrence: occurrence, category: category)
                .onTapGesture {
                  selectedOccurrence = occurrence
                }
            }
          }
        }
      }
    }
    .listStyle(.insetGrouped)
    .sheet(item: $selectedOccurrence) { occurrence in
      EventDetailView(occurrence: occurrence)
    }
  }
  
  private func sectionHeader(for date: Date) -> String {
    let formatter = DateFormatter()
    formatter.dateStyle = .medium
    return formatter.string(from: date)
  }
}

struct OccurrenceRow: View {
  let occurrence: EventOccurrence
  let category: Category
  
  var body: some View {
    HStack(spacing: 12) {
      Image(systemName: category.icon)
        .font(.title3)
        .foregroundColor(Color(hex: category.colorHex))
        .frame(width: 32)
      
      VStack(alignment: .leading, spacing: 4) {
        Text(occurrence.title)
          .font(.headline)
        
        HStack(spacing: 8) {
          Text(timeString(for: occurrence.occurrenceDate))
            .font(.subheadline)
            .foregroundColor(.secondary)
          
          if let location = occurrence.location {
            Text("·")
              .foregroundColor(.secondary)
            Text(location)
              .font(.subheadline)
              .foregroundColor(.secondary)
              .lineLimit(1)
          }
        }
      }
      
      Spacer()
      
      Text(category.name)
        .font(.caption2)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color(hex: category.colorHex).opacity(0.2))
        .cornerRadius(4)
    }
    .padding(.vertical, 4)
  }
  
  private func timeString(for date: Date) -> String {
    let formatter = DateFormatter()
    formatter.timeStyle = .short
    return formatter.string(from: date)
  }
}
