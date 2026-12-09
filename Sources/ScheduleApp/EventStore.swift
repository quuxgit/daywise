import Foundation

final class EventStore: ObservableObject {
  @Published var events: [Event] = []

  init() {
    load()
  }

  func load() {
    guard let data = AppGroup.userDefaults.data(forKey: AppGroup.eventsKey) else { return }
    events = (try? JSONDecoder().decode([Event].self, from: data)) ?? []
  }

  func save() {
    guard let data = try? JSONEncoder().encode(events) else { return }
    AppGroup.userDefaults.set(data, forKey: AppGroup.eventsKey)
  }

  func add(_ event: Event) {
    events.append(event)
    save()
  }

  func update(_ event: Event) {
    guard let index = events.firstIndex(where: { $0.id == event.id }) else { return }
    events[index] = event
    save()
  }

  func delete(_ event: Event) {
    events.removeAll { $0.id == event.id }
    save()
  }

  func eventsForToday() -> [Event] {
    let weekday = Calendar.current.component(.weekday, from: Date())
    let converted = weekday == 1 ? 7 : weekday - 1
    return events.filter { $0.dayOfWeek == converted }.sorted { $0.hour < $1.hour || ($0.hour == $1.hour && $0.minute < $1.minute) }
  }

  func currentOrNextEvent() -> Event? {
    let now = Date()
    let calendar = Calendar.current
    let hour = calendar.component(.hour, from: now)
    let minute = calendar.component(.minute, from: now)
    let weekday = calendar.component(.weekday, from: now)
    let converted = weekday == 1 ? 7 : weekday - 1

    let todayEvents = events.filter { $0.dayOfWeek == converted }
      .sorted { ($0.hour, $0.minute) < ($1.hour, $1.minute) }

    if let current = todayEvents.first(where: { ($0.hour, $0.minute) <= (hour, minute) }) {
      return current
    }
    return todayEvents.first
  }
}