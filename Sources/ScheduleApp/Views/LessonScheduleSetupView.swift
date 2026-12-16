import SwiftUI

struct LessonScheduleSetupView: View {
  @EnvironmentObject private var store: EventStore
  @Environment(\.dismiss) private var dismiss
  
  @State private var template = LessonScheduleTemplate()
  @State private var selectedCategoryId: UUID?
  @State private var hasReminder = false
  @State private var reminderMinutes = 15
  @State private var saveAsTemplate = false
  @State private var showingSavedTemplates = false
  @State private var showingImportExport = false
  @State private var selectedDay = 1
  @State private var editingLessonIndex: Int?
  @State private var editingLessonDay: Int?
  
  private let reminderOptions = [5, 10, 15, 30, 60]
  private let weekdays = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
  
  struct EditingLesson: Identifiable {
    let id = UUID()
    let day: Int
    let index: Int
  }
  
  private var editingLessonBinding: Binding<EditingLesson?> {
    Binding(
      get: {
        guard let day = editingLessonDay, let index = editingLessonIndex else { return nil }
        return EditingLesson(day: day, index: index)
      },
      set: { (newValue: EditingLesson?) in
        editingLessonDay = newValue?.day
        editingLessonIndex = newValue?.index
      }
    )
  }
  
  var body: some View {
    NavigationView {
      VStack(spacing: 0) {
        dayTabsHeader
        
        Form {
          if selectedDay == 0 {
            quickActionsSection
            templateNameSection
            scheduleSettingsSection
            categorySection
            reminderSection
            summerExclusionSection
            saveTemplateSection
          } else {
            dayLessonsSection
            breaksSection
          }
        }
      }
      .navigationTitle("Lesson Schedule")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .navigationBarLeading) {
          Button("Cancel") {
            dismiss()
          }
        }
        ToolbarItem(placement: .navigationBarTrailing) {
          Button("Create") {
            createSchedule()
          }
          .disabled(!canCreate)
        }
      }
      .onAppear {
        if selectedCategoryId == nil {
          selectedCategoryId = store.categories.first?.id
        }
      }
      .sheet(isPresented: $showingSavedTemplates) {
        SavedTemplatesView(onSelect: { selectedTemplate in
          template = selectedTemplate
          showingSavedTemplates = false
        })
      }
      .sheet(isPresented: $showingImportExport) {
        ImportExportView(template: $template)
      }
      .sheet(item: $editingLessonBinding) { editingLesson in
        if let lessons = template.scheduleByDay[editingLesson.day],
           editingLesson.index < lessons.count {
          EditLessonView(lesson: Binding(
            get: { template.scheduleByDay[editingLesson.day]?[editingLesson.index] ?? lessons[editingLesson.index] },
            set: { newLesson in
              var updatedLessons = template.scheduleByDay[editingLesson.day] ?? []
              if editingLesson.index < updatedLessons.count {
                updatedLessons[editingLesson.index] = newLesson
                template.scheduleByDay[editingLesson.day] = updatedLessons
              }
            }
          ))
        }
      }
    }
  }
  
  private var canCreate: Bool {
    !template.name.isEmpty && !template.scheduleByDay.isEmpty && selectedCategoryId != nil
  }
  
  private var dayTabsHeader: some View {
    ScrollView(.horizontal, showsIndicators: false) {
      HStack(spacing: 0) {
        Button {
          selectedDay = 0
        } label: {
          Text("General")
            .font(.subheadline)
            .fontWeight(selectedDay == 0 ? .semibold : .regular)
            .foregroundColor(selectedDay == 0 ? .white : .primary)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(selectedDay == 0 ? Color.blue : Color.clear)
            .cornerRadius(8)
        }
        
        ForEach(1...7, id: \.self) { day in
          Button {
            selectedDay = day
          } label: {
            VStack(spacing: 2) {
              Text(weekdays[day - 1])
                .font(.subheadline)
                .fontWeight(selectedDay == day ? .semibold : .regular)
              
              if let lessons = template.scheduleByDay[day], !lessons.isEmpty {
                Text("\(lessons.count)")
                  .font(.caption2)
                  .foregroundColor(selectedDay == day ? .white.opacity(0.8) : .secondary)
              }
            }
            .foregroundColor(selectedDay == day ? .white : .primary)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(selectedDay == day ? Color.blue : Color.clear)
            .cornerRadius(8)
          }
        }
      }
      .padding(.horizontal)
      .padding(.vertical, 8)
    }
    .background(Color(uiColor: .systemGroupedBackground))
  }
  
  private var quickActionsSection: some View {
    Section {
      Button("Load Saved Template") {
        showingSavedTemplates = true
      }
      
      Menu("Use Preset") {
        Button("Shift 1 (8:00)") {
          template = .preset(shift: 1)
        }
        Button("Shift 2 (14:00)") {
          template = .preset(shift: 2)
        }
      }
      
      Button("Import/Export") {
        showingImportExport = true
      }
    }
  }
  
  private var templateNameSection: some View {
    Section {
      TextField("Schedule Name", text: $template.name)
    }
  }
  
  private var scheduleSettingsSection: some View {
    Section(header: Text("Schedule Settings")) {
      DatePicker("Start Time", selection: $template.startTime, displayedComponents: .hourAndMinute)
      
      Stepper(value: $template.lessonDurationMinutes, in: 30...120, step: 5) {
        HStack {
          Text("Lesson Duration")
          Spacer()
          Text("\(template.lessonDurationMinutes) min")
            .foregroundColor(.secondary)
        }
      }
    }
  }
  
  private var dayLessonsSection: some View {
    Section(header: Text("\(weekdays[selectedDay - 1]) Lessons")) {
      let lessons = template.scheduleByDay[selectedDay] ?? []
      
      if lessons.isEmpty {
        Text("No lessons for this day")
          .foregroundColor(.secondary)
      } else {
        ForEach(lessons.indices, id: \.self) { index in
          let lesson = lessons[index]
          HStack {
            VStack(alignment: .leading, spacing: 4) {
              Text(lesson.title)
                .font(.body)
              
              let time = template.calculateLessonTime(position: lesson.position)
              let timeString = formatTimeRange(start: time.start, end: time.end)
              Text(timeString)
                .font(.caption)
                .foregroundColor(.secondary)
              
              if let location = lesson.location, !location.isEmpty {
                Text(location)
                  .font(.caption2)
                  .foregroundColor(.secondary)
              }
            }
            .contentShape(Rectangle())
            .onTapGesture {
              editingLessonDay = selectedDay
              editingLessonIndex = index
            }
            
            Spacer()
            
            Button(action: {
              var updatedLessons = template.scheduleByDay[selectedDay] ?? []
              updatedLessons.remove(at: index)
              for i in updatedLessons.indices {
                updatedLessons[i].position = i
              }
              if updatedLessons.isEmpty {
                template.scheduleByDay.removeValue(forKey: selectedDay)
              } else {
                template.scheduleByDay[selectedDay] = updatedLessons
              }
            }) {
              Image(systemName: "trash")
                .foregroundColor(.red)
            }
          }
        }
      }
      
      Button("Add Lesson") {
        addLessonToDay(selectedDay)
      }
    }
  }
  
  private var breaksSection: some View {
    let lessons = template.scheduleByDay[selectedDay] ?? []
    let lessonCount = lessons.count
    
    return Section(header: Text("Breaks (minutes after each lesson)")) {
      if lessonCount == 0 {
        Text("Add lessons first")
          .foregroundColor(.secondary)
      } else {
        ForEach(0..<lessonCount, id: \.self) { index in
          if index < template.breaks.count {
            HStack {
              Text("After lesson \(index + 1)")
              Spacer()
              TextField("", value: Binding(
                get: { template.breaks[index] },
                set: { template.breaks[index] = max(0, $0) }
              ), format: .number)
              .keyboardType(.numberPad)
              .multilineTextAlignment(.trailing)
              .frame(width: 60)
              Text("min")
                .foregroundColor(.secondary)
            }
          }
        }
        
        if template.breaks.count < lessonCount {
          Button("Add Break") {
            template.breaks.append(10)
          }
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
  
  private var reminderSection: some View {
    Section {
      Toggle("Reminder", isOn: $hasReminder)
      
      if hasReminder {
        Picker("Remind before", selection: $reminderMinutes) {
          ForEach(reminderOptions, id: \.self) { minutes in
            Text("\(minutes) min").tag(minutes)
          }
        }
      }
    }
  }
  
  private var summerExclusionSection: some View {
    Section(header: Text("Schedule Period")) {
      Toggle("Exclude Summer (June-August)", isOn: $template.excludeSummerMonths)
    }
  }
  
  private var saveTemplateSection: some View {
    Section {
      Toggle("Save as Template", isOn: $saveAsTemplate)
    }
  }
  
  private func addLessonToDay(_ day: Int) {
    var lessons = template.scheduleByDay[day] ?? []
    let position = lessons.count
    
    let newLesson = LessonScheduleTemplate.LessonSlot(
      id: UUID(),
      position: position,
      title: "Lesson \(position + 1)",
      location: nil
    )
    
    lessons.append(newLesson)
    template.scheduleByDay[day] = lessons
    
    if template.breaks.count < lessons.count {
      template.breaks.append(10)
    }
  }
  
  private func formatTimeRange(start: DateComponents, end: DateComponents) -> String {
    let startStr = String(format: "%02d:%02d", start.hour ?? 0, start.minute ?? 0)
    let endStr = String(format: "%02d:%02d", end.hour ?? 0, end.minute ?? 0)
    return "\(startStr) - \(endStr)"
  }
  
  private func createSchedule() {
    guard let categoryId = selectedCategoryId else { return }
    
    if saveAsTemplate {
      store.saveTemplate(template)
    }
    
    let events = template.generateEvents(
      categoryId: categoryId,
      reminderMinutes: hasReminder ? reminderMinutes : nil
    )
    
    for event in events {
      store.add(event)
    }
    
    dismiss()
  }
}

struct SavedTemplatesView: View {
  @EnvironmentObject private var store: EventStore
  @Environment(\.dismiss) private var dismiss
  let onSelect: (LessonScheduleTemplate) -> Void
  
  var body: some View {
    NavigationView {
      List {
        if store.savedTemplates.isEmpty {
          Text("No saved templates")
            .foregroundColor(.secondary)
        } else {
          ForEach(store.savedTemplates) { template in
            Button {
              onSelect(template)
              dismiss()
            } label: {
              VStack(alignment: .leading, spacing: 4) {
                Text(template.name)
                  .font(.headline)
                let totalLessons = template.scheduleByDay.values.reduce(0) { $0 + $1.count }
                Text("\(totalLessons) lessons • \(template.lessonDurationMinutes) min")
                  .font(.caption)
                  .foregroundColor(.secondary)
              }
            }
            .swipeActions {
              Button(role: .destructive) {
                store.deleteTemplate(template)
              } label: {
                Label("Delete", systemImage: "trash")
              }
            }
          }
        }
      }
      .navigationTitle("Saved Templates")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .navigationBarTrailing) {
          Button("Cancel") {
            dismiss()
          }
        }
      }
    }
  }
}

struct ImportExportView: View {
  @Binding var template: LessonScheduleTemplate
  @Environment(\.dismiss) private var dismiss
  @State private var jsonText = ""
  @State private var showingError = false
  @State private var errorMessage = ""
  
  var body: some View {
    NavigationView {
      Form {
        Section(header: Text("Export")) {
          Button("Copy Template as JSON") {
            if let json = template.toJSON() {
              UIPasteboard.general.string = json
            }
          }
        }
        
        Section(header: Text("Import")) {
          TextEditor(text: $jsonText)
            .frame(height: 200)
            .font(.system(.caption, design: .monospaced))
          
          Button("Import from JSON") {
            importTemplate()
          }
        }
      }
      .navigationTitle("Import/Export")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .navigationBarTrailing) {
          Button("Done") {
            dismiss()
          }
        }
      }
      .alert("Import Error", isPresented: $showingError) {
        Button("OK") {}
      } message: {
        Text(errorMessage)
      }
    }
  }
  
  private func importTemplate() {
    guard let imported = LessonScheduleTemplate.fromJSON(jsonText) else {
      errorMessage = "Invalid JSON format"
      showingError = true
      return
    }
    template = imported
    dismiss()
  }
}

struct LessonScheduleSetupView_Previews: PreviewProvider {
  static var previews: some View {
    LessonScheduleSetupView()
      .environmentObject(EventStore())
  }
}
