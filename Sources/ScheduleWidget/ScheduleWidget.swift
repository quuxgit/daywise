import WidgetKit
import SwiftUI

struct ScheduleWidgetEntryView: View {
  var entry: ScheduleEntry
  @Environment(\.widgetFamily) var family
  
  var body: some View {
    if let occurrence = entry.occurrence, let category = entry.category {
      VStack(alignment: .leading, spacing: 8) {
        if entry.settings.showClock {
          clockRow
          Divider()
        }
        
        eventInfo(occurrence: occurrence, category: category)
        
        if entry.settings.showProgressBar && isEventActive(occurrence) {
          progressBar(occurrence: occurrence, category: category)
        }
        
        Spacer()
        
        categoryBadge(category: category)
      }
      .padding()
    } else {
      VStack {
        if entry.settings.showClock {
          clockRow
          Spacer()
        }
        Image(systemName: "calendar")
          .font(.title2)
          .foregroundColor(.secondary)
        Text("No upcoming events")
          .font(.caption)
          .foregroundColor(.secondary)
        Spacer()
      }
      .padding()
    }
  }
  
  private var clockRow: some View {
    HStack {
      VStack(alignment: .leading, spacing: 2) {
        Text(currentTime)
          .font(.title2)
          .fontWeight(.semibold)
        if entry.settings.showWeekday {
          Text(currentWeekday)
            .font(.caption)
            .foregroundColor(.secondary)
        }
      }
      Spacer()
    }
  }
  
  private func eventInfo(occurrence: EventOccurrence, category: Category) -> some View {
    HStack(spacing: 6) {
      Image(systemName: category.icon)
        .font(.caption)
        .foregroundColor(Color(hex: category.colorHex))
      
      VStack(alignment: .leading, spacing: 2) {
        Text(occurrence.title)
          .font(.headline)
          .lineLimit(1)
        
        Text(eventTimeRange(occurrence))
          .font(.caption)
          .foregroundColor(.secondary)
        
        if let location = occurrence.location, !location.isEmpty {
          Text(location)
            .font(.caption2)
            .foregroundColor(.secondary)
            .lineLimit(1)
        }
      }
      
      Spacer()
    }
  }
  
  private func progressBar(occurrence: EventOccurrence, category: Category) -> some View {
    let progress = calculateProgress(occurrence)
    
    return VStack(alignment: .leading, spacing: 4) {
      HStack {
        Text("In progress")
          .font(.caption2)
          .foregroundColor(.secondary)
        Spacer()
        Text(timeRemaining(occurrence))
          .font(.caption2)
          .foregroundColor(.secondary)
      }
      
      GeometryReader { geometry in
        ZStack(alignment: .leading) {
          Rectangle()
            .fill(Color.gray.opacity(0.2))
            .frame(height: 4)
            .cornerRadius(2)
          
          Rectangle()
            .fill(Color(hex: category.colorHex))
            .frame(width: geometry.size.width * CGFloat(progress), height: 4)
            .cornerRadius(2)
        }
      }
      .frame(height: 4)
    }
  }
  
  private func categoryBadge(category: Category) -> some View {
    Text(category.name)
      .font(.caption2)
      .padding(.horizontal, 8)
      .padding(.vertical, 4)
      .background(Color(hex: category.colorHex).opacity(0.2))
      .cornerRadius(4)
  }
  
  private var currentTime: String {
    let formatter = DateFormatter()
    formatter.timeStyle = .short
    return formatter.string(from: entry.date)
  }
  
  private var currentWeekday: String {
    let formatter = DateFormatter()
    formatter.dateFormat = "EEEE, MMM d"
    return formatter.string(from: entry.date)
  }
  
  private func eventTimeRange(_ occurrence: EventOccurrence) -> String {
    let formatter = DateFormatter()
    formatter.timeStyle = .short
    let start = formatter.string(from: occurrence.occurrenceDate)
    let end = formatter.string(from: occurrence.endDate)
    return "\(start) - \(end)"
  }
  
  private func isEventActive(_ occurrence: EventOccurrence) -> Bool {
    entry.date >= occurrence.occurrenceDate && entry.date <= occurrence.endDate
  }
  
  private func calculateProgress(_ occurrence: EventOccurrence) -> Double {
    guard isEventActive(occurrence) else { return 0 }
    
    let total = occurrence.endDate.timeIntervalSince(occurrence.occurrenceDate)
    let elapsed = entry.date.timeIntervalSince(occurrence.occurrenceDate)
    
    return min(max(elapsed / total, 0), 1)
  }
  
  private func timeRemaining(_ occurrence: EventOccurrence) -> String {
    let remaining = Int(occurrence.endDate.timeIntervalSince(entry.date) / 60)
    return "\(remaining)m left"
  }
  
  private func timeString(for date: Date) -> String {
    let formatter = DateFormatter()
    formatter.timeStyle = .short
    return formatter.string(from: date)
  }
}

struct MediumScheduleWidgetView: View {
  var entry: ScheduleEntry
  
  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      if entry.settings.showClock {
        HStack {
          VStack(alignment: .leading, spacing: 2) {
            Text(currentTime)
              .font(.title)
              .fontWeight(.bold)
            if entry.settings.showWeekday {
              Text(currentDate)
                .font(.caption)
                .foregroundColor(.secondary)
            }
          }
          Spacer()
        }
        
        Divider()
      }
      
      if entry.upcomingOccurrences.isEmpty {
        Spacer()
        HStack {
          Spacer()
          VStack {
            Image(systemName: "checkmark.circle")
              .font(.title2)
              .foregroundColor(.green)
            Text("All clear")
              .font(.subheadline)
              .foregroundColor(.secondary)
          }
          Spacer()
        }
        Spacer()
      } else {
        VStack(alignment: .leading, spacing: 6) {
          Text("Next Events")
            .font(.caption)
            .foregroundColor(.secondary)
            .textCase(.uppercase)
          
          ForEach(Array(entry.upcomingOccurrences.prefix(3))) { occurrence in
            if let category = entry.categoriesMap[occurrence.categoryId] {
              HStack(spacing: 8) {
                Image(systemName: category.icon)
                  .font(.caption)
                  .foregroundColor(Color(hex: category.colorHex))
                
                VStack(alignment: .leading, spacing: 2) {
                  Text(occurrence.title)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .lineLimit(1)
                  Text(timeString(for: occurrence.occurrenceDate))
                    .font(.caption2)
                    .foregroundColor(.secondary)
                }
                
                Spacer()
                
                if entry.settings.showNextEvent && isEventSoon(occurrence) {
                  Text("Soon")
                    .font(.caption2)
                    .foregroundColor(.white)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.orange)
                    .cornerRadius(4)
                }
              }
            }
          }
        }
        Spacer()
      }
    }
    .padding()
  }
  
  private var currentTime: String {
    let formatter = DateFormatter()
    formatter.timeStyle = .short
    return formatter.string(from: entry.date)
  }
  
  private var currentDate: String {
    let formatter = DateFormatter()
    formatter.dateFormat = "EEEE, MMMM d"
    return formatter.string(from: entry.date)
  }
  
  private func isEventSoon(_ occurrence: EventOccurrence) -> Bool {
    let timeUntil = occurrence.occurrenceDate.timeIntervalSince(entry.date)
    return timeUntil > 0 && timeUntil <= 900
  }
  
  private func timeString(for date: Date) -> String {
    let formatter = DateFormatter()
    formatter.timeStyle = .short
    return formatter.string(from: date)
  }
}

struct ScheduleWidget: Widget {
  let kind: String = "ScheduleWidget"

  var body: some WidgetConfiguration {
    StaticConfiguration(kind: kind, provider: ScheduleTimelineProvider()) { entry in
      if entry.family == .systemMedium {
        MediumScheduleWidgetView(entry: entry)
      } else {
        ScheduleWidgetEntryView(entry: entry)
      }
    }
    .configurationDisplayName("Daywise")
    .description("Shows your upcoming events")
    .supportedFamilies([.systemSmall, .systemMedium])
  }
}

@main
struct ScheduleWidgetBundle: WidgetBundle {
  var body: some Widget {
    ScheduleWidget()
  }
}
