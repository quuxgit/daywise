import Foundation
import Combine
import WidgetKit

final class EventStore: ObservableObject {
  @Published var events: [Event] = []
  @Published var categories: [Category] = []
  @Published var settings: AppSettings = .default
  @Published var savedTemplates: [LessonScheduleTemplate] = []
  
  private let recurrenceService: RecurrenceService
  #if !WIDGET_EXTENSION
  private let notificationScheduler: NotificationScheduler?
  #endif
  
  #if !WIDGET_EXTENSION
  init(
    recurrenceService: RecurrenceService = RecurrenceService(),
    notificationScheduler: NotificationScheduler? = NotificationScheduler()
  ) {
    self.recurrenceService = recurrenceService
    self.notificationScheduler = notificationScheduler
    load()
  }
  #else
  init(recurrenceService: RecurrenceService = RecurrenceService()) {
    self.recurrenceService = recurrenceService
    load()
  }
  #endif
  
  func load() {
    if let eventsData = AppGroup.userDefaults.data(forKey: AppGroup.eventsKey) {
      events = (try? JSONDecoder().decode([Event].self, from: eventsData)) ?? []
    }
    
    if let categoriesData = AppGroup.userDefaults.data(forKey: AppGroup.categoriesKey) {
      categories = (try? JSONDecoder().decode([Category].self, from: categoriesData)) ?? []
    }
    
    if categories.isEmpty {
      categories = Category.defaultCategories
      saveCategories()
    }
    
    if let settingsData = AppGroup.userDefaults.data(forKey: AppGroup.settingsKey) {
      settings = (try? JSONDecoder().decode(AppSettings.self, from: settingsData)) ?? .default
    }
    
    if let templatesData = AppGroup.userDefaults.data(forKey: AppGroup.templatesKey) {
      savedTemplates = (try? JSONDecoder().decode([LessonScheduleTemplate].self, from: templatesData)) ?? []
    }
  }
  
  func save() {
    if let data = try? JSONEncoder().encode(events) {
      AppGroup.userDefaults.set(data, forKey: AppGroup.eventsKey)
    }
    #if !WIDGET_EXTENSION
    WidgetCenter.shared.reloadAllTimelines()
    #endif
  }
  
  private func saveCategories() {
    if let data = try? JSONEncoder().encode(categories) {
      AppGroup.userDefaults.set(data, forKey: AppGroup.categoriesKey)
    }
    #if !WIDGET_EXTENSION
    WidgetCenter.shared.reloadAllTimelines()
    #endif
  }
  
  func saveSettings() {
    if let data = try? JSONEncoder().encode(settings) {
      AppGroup.userDefaults.set(data, forKey: AppGroup.settingsKey)
    }
    #if !WIDGET_EXTENSION
    WidgetCenter.shared.reloadAllTimelines()
    #endif
  }
  
  func saveTemplates() {
    if let data = try? JSONEncoder().encode(savedTemplates) {
      AppGroup.userDefaults.set(data, forKey: AppGroup.templatesKey)
    }
  }
  
  func saveTemplate(_ template: LessonScheduleTemplate) {
    if let index = savedTemplates.firstIndex(where: { $0.id == template.id }) {
      savedTemplates[index] = template
    } else {
      savedTemplates.append(template)
    }
    saveTemplates()
  }
  
  func deleteTemplate(_ template: LessonScheduleTemplate) {
    savedTemplates.removeAll { $0.id == template.id }
    saveTemplates()
  }
  
  func add(_ event: Event) {
    events.append(event)
    save()
    #if !WIDGET_EXTENSION
    Task {
      await notificationScheduler?.scheduleNotifications(for: event)
    }
    #endif
  }
  
  func update(_ event: Event) {
    guard let index = events.firstIndex(where: { $0.id == event.id }) else { return }
    #if !WIDGET_EXTENSION
    let oldEvent = events[index]
    #endif
    events[index] = event
    save()
    #if !WIDGET_EXTENSION
    Task {
      notificationScheduler?.cancelNotifications(for: oldEvent)
      await notificationScheduler?.scheduleNotifications(for: event)
    }
    #endif
  }
  
  func delete(_ event: Event) {
    events.removeAll { $0.id == event.id }
    save()
    #if !WIDGET_EXTENSION
    notificationScheduler?.cancelNotifications(for: event)
    #endif
  }
  
  func cancelOccurrence(eventId: UUID, on occurrenceDate: Date) {
    guard let index = events.firstIndex(where: { $0.id == eventId }) else { return }
    var event = events[index]
    event.recurrence.exceptionDates.insert(occurrenceDate)
    events[index] = event
    save()
    #if !WIDGET_EXTENSION
    notificationScheduler?.cancelNotification(for: eventId, on: occurrenceDate)
    #endif
  }
  
  #if !WIDGET_EXTENSION
  func requestNotificationPermission() async throws {
    guard let scheduler = notificationScheduler else { return }
    try await scheduler.requestAuthorization()
  }
  
  func rescheduleAllNotifications() async {
    guard let scheduler = notificationScheduler else { return }
    await scheduler.rescheduleAll(events: events)
  }
  #endif
  
  func addCategory(_ category: Category) {
    categories.append(category)
    saveCategories()
  }
  
  func updateCategory(_ category: Category) {
    guard let index = categories.firstIndex(where: { $0.id == category.id }) else { return }
    categories[index] = category
    saveCategories()
  }
  
  func deleteCategory(_ category: Category) throws {
    let hasEvents = events.contains { $0.categoryId == category.id }
    guard !hasEvents else {
      throw CategoryError.hasAssociatedEvents
    }
    categories.removeAll { $0.id == category.id }
    saveCategories()
  }
  
  func category(for id: UUID) -> Category? {
    categories.first { $0.id == id }
  }
  
  func occurrences(in dateRange: DateInterval) -> [EventOccurrence] {
    events.flatMap { event in
      recurrenceService.occurrences(for: event, in: dateRange)
    }.sorted { $0.occurrenceDate < $1.occurrenceDate }
  }
  
  func occurrencesForDay(_ date: Date) -> [EventOccurrence] {
    let calendar = Calendar.current
    let start = calendar.startOfDay(for: date)
    guard let end = calendar.date(byAdding: .day, value: 1, to: start) else {
      return []
    }
    let range = DateInterval(start: start, end: end)
    return occurrences(in: range)
  }
  
  func currentOrNextOccurrence() -> EventOccurrence? {
    let now = Date()
    let calendar = Calendar.current
    
    let startOfDay = calendar.startOfDay(for: now)
    guard let endOfWeek = calendar.date(byAdding: .day, value: 7, to: now) else {
      return nil
    }
    
    let range = DateInterval(start: startOfDay, end: endOfWeek)
    let upcoming = occurrences(in: range).filter { $0.occurrenceDate >= now }
    
    return upcoming.first
  }
  
  func bulkUpdateEvents(matching title: String, with updates: (inout Event) -> Void) {
    var updated = false
    for index in events.indices {
      if events[index].title == title {
        updates(&events[index])
        updated = true
      }
    }
    if updated {
      save()
      #if !WIDGET_EXTENSION
      Task {
        await rescheduleAllNotifications()
      }
      #endif
    }
  }
  
  enum CategoryError: LocalizedError {
    case hasAssociatedEvents
    
    var errorDescription: String? {
      switch self {
      case .hasAssociatedEvents:
        return "Cannot delete category with associated events"
      }
    }
  }
}
