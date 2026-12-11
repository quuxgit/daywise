import WidgetKit
import SwiftUI

struct ScheduleWidgetEntryView: View {
  var entry: ScheduleEntry
  
  var body: some View {
    if let occurrence = entry.occurrence, let category = entry.category {
      VStack(alignment: .leading, spacing: 6) {
        HStack(spacing: 6) {
          Image(systemName: category.icon)
            .font(.caption)
            .foregroundColor(Color(hex: category.colorHex))
          
          Text(occurrence.title)
            .font(.headline)
            .lineLimit(1)
        }
        
        Text(timeString(for: occurrence.occurrenceDate))
          .font(.subheadline)
          .foregroundColor(.secondary)
        
        if let location = occurrence.location {
          Text(location)
            .font(.caption2)
            .foregroundColor(.secondary)
            .lineLimit(1)
        }
        
        Spacer()
        
        Text(category.name)
          .font(.caption2)
          .padding(.horizontal, 8)
          .padding(.vertical, 4)
          .background(Color(hex: category.colorHex).opacity(0.2))
          .cornerRadius(4)
      }
      .padding()
    } else {
      VStack {
        Image(systemName: "calendar")
          .font(.title2)
          .foregroundColor(.secondary)
        Text("No upcoming events")
          .font(.caption)
          .foregroundColor(.secondary)
      }
      .padding()
    }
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
    VStack(alignment: .leading, spacing: 8) {
      Text("Upcoming")
        .font(.caption)
        .foregroundColor(.secondary)
      
      if entry.upcomingOccurrences.isEmpty {
        Spacer()
        Text("No upcoming events")
          .font(.subheadline)
          .foregroundColor(.secondary)
        Spacer()
      } else {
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
            }
          }
        }
        Spacer()
      }
    }
    .padding()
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
