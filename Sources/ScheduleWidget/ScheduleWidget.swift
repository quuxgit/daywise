import WidgetKit
import SwiftUI

struct ScheduleWidgetEntryView: View {
  var entry: ScheduleEntry

  var body: some View {
    VStack(alignment: .leading, spacing: 6) {
      if let event = entry.event {
        Text(event.title)
          .font(.headline)
          .lineLimit(1)
        Text("\(event.dayName) · \(event.timeString)")
          .font(.subheadline)
          .foregroundColor(.secondary)
        Text(event.type.rawValue)
          .font(.caption2)
          .foregroundColor(.blue)
      } else {
        Text("Нет событий")
          .font(.headline)
          .foregroundColor(.secondary)
      }
    }
    .padding()
  }
}

struct ScheduleWidget: Widget {
  let kind: String = "ScheduleWidget"

  var body: some WidgetConfiguration {
    StaticConfiguration(kind: kind, provider: ScheduleTimelineProvider()) { entry in
      ScheduleWidgetEntryView(entry: entry)
    }
    .configurationDisplayName("Расписание")
    .description("Показывает ближайшее событие из приложения")
    .supportedFamilies([.systemSmall, .systemMedium])
  }
}

@main
struct ScheduleWidgetBundle: WidgetBundle {
  var body: some Widget {
    ScheduleWidget()
  }
}