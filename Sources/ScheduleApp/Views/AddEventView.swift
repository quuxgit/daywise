import SwiftUI

struct AddEventView: View {
  @EnvironmentObject private var store: EventStore
  @Environment(\.dismiss) private var dismiss
  
  @State private var title = ""
  @State private var startDate = Date()
  @State private var durationMinutes = 60
  @State private var selectedCategoryId: UUID?
  @State private var location = ""
  @State private var notes = ""
  @State private var hasReminder = false
  @State private var reminderOffsetMinutes = 15
  @State private var repeats = false
  @State private var selectedDays: Set<Int> = []
  @State private var repeatInterval = 1
  @State private var hasEndDate = false
  @State private var endDate = Date()
  
  private let durationOptions = [15, 30, 45, 60, 90, 120, 180, 240]
  private let reminderOptions = [5, 10, 15, 30, 60]
  private let weekdays = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
  
  var body: some View {
    NavigationView {
      Form {
        titleSection
        dateTimeSection
        categorySection
        locationSection
        notesSection
        reminderSection
        recurrenceSection
      }
      .navigationTitle("New Event")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .navigationBarLeading) {
          Button("Cancel") {
            dismiss()
          }
        }
        ToolbarItem(placement: .navigationBarTrailing) {
          Button("Save") {
            saveEvent()
          }
          .disabled(title.isEmpty || selectedCategoryId == nil)
        }
      }
      .onAppear {
        if selectedCategoryId == nil {
          selectedCategoryId = store.categories.first?.id
        }
      }
    }
  }
  
  private var titleSection: some View {
    Section {
      TextField("Title", text: $title)
    }
  }
  
  private var dateTimeSection: some View {
    Section {
      DatePicker("Start", selection: $startDate)
      
      Picker("Duration", selection: $durationMinutes) {
        ForEach(durationOptions, id: \.self) { minutes in
          Text("\(minutes) min").tag(minutes)
        }
      }
    }
  }
  
  private var categorySection: some View {
    Section(header: Text("Category")) {
      ScrollView(.horizontal, showsIndicators: false) {
        HStack(spacing: 12) {
          ForEach(store.categories) { category in
            CategoryChip(
              category: category,
              isSelected: selectedCategoryId == category.id
            )
            .onTapGesture {
              selectedCategoryId = category.id
            }
          }
        }
        .padding(.vertical, 8)
      }
    }
  }
  
  private var locationSection: some View {
    Section {
      TextField("Location (optional)", text: $location)
    }
  }
  
  private var notesSection: some View {
    Section {
      TextField("Notes (optional)", text: $notes, axis: .vertical)
        .lineLimit(3...6)
    }
  }
  
  private var reminderSection: some View {
    Section {
      Toggle("Reminder", isOn: $hasReminder)
      
      if hasReminder {
        Picker("Remind before", selection: $reminderOffsetMinutes) {
          ForEach(reminderOptions, id: \.self) { minutes in
            Text("\(minutes) min").tag(minutes)
          }
        }
      }
    }
  }
  
  private var recurrenceSection: some View {
    Section(header: Text("Repeat")) {
      Toggle("Repeat", isOn: $repeats)
      
      if repeats {
        HStack {
          Text("Days")
          Spacer()
          HStack(spacing: 8) {
            ForEach(1...7, id: \.self) { day in
              DayChip(
                label: weekdays[day - 1],
                isSelected: selectedDays.contains(day)
              )
              .onTapGesture {
                if selectedDays.contains(day) {
                  selectedDays.remove(day)
                } else {
                  selectedDays.insert(day)
                }
              }
            }
          }
        }
        
        Picker("Every", selection: $repeatInterval) {
          Text("Week").tag(1)
          Text("2 Weeks").tag(2)
        }
        .pickerStyle(.segmented)
        
        Toggle("End date", isOn: $hasEndDate)
        
        if hasEndDate {
          DatePicker("Ends", selection: $endDate, displayedComponents: .date)
        }
      }
    }
  }
  
  private func saveEvent() {
    guard let categoryId = selectedCategoryId else { return }
    
    let recurrenceType: RecurrenceRule.RecurrenceType
    if repeats && !selectedDays.isEmpty {
      if repeatInterval == 1 {
        recurrenceType = .weekly(daysOfWeek: selectedDays)
      } else {
        recurrenceType = .biweekly(daysOfWeek: selectedDays, anchorDate: startDate)
      }
    } else {
      recurrenceType = .none
    }
    
    let recurrence = RecurrenceRule(
      type: recurrenceType,
      endDate: hasEndDate ? endDate : nil,
      exceptionDates: []
    )
    
    let event = Event(
      id: UUID(),
      title: title,
      startDate: startDate,
      durationMinutes: durationMinutes,
      categoryId: categoryId,
      location: location.isEmpty ? nil : location,
      notes: notes.isEmpty ? nil : notes,
      reminderOffsetMinutes: hasReminder ? reminderOffsetMinutes : nil,
      recurrence: recurrence
    )
    
    store.add(event)
    dismiss()
  }
}

struct CategoryChip: View {
  let category: Category
  let isSelected: Bool
  
  var body: some View {
    HStack(spacing: 6) {
      Image(systemName: category.icon)
      Text(category.name)
        .font(.subheadline)
    }
    .padding(.horizontal, 12)
    .padding(.vertical, 8)
    .background(
      isSelected
        ? Color(hex: category.colorHex)
        : Color(hex: category.colorHex).opacity(0.2)
    )
    .foregroundColor(isSelected ? .white : Color(hex: category.colorHex))
    .cornerRadius(16)
  }
}

struct DayChip: View {
  let label: String
  let isSelected: Bool
  
  var body: some View {
    Text(label)
      .font(.caption2)
      .fontWeight(.medium)
      .foregroundColor(isSelected ? .white : .primary)
      .frame(width: 32, height: 32)
      .background(isSelected ? Color.blue : Color.gray.opacity(0.2))
      .clipShape(Circle())
  }
}
