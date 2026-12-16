import SwiftUI

struct LessonScheduleSetupView: View {
  @EnvironmentObject private var store: EventStore
  @Environment(\.dismiss) private var dismiss
  
  @State private var template = LessonScheduleTemplate()
  @State private var selectedCategoryId: UUID?
  @State private var hasReminder = false
  @State private var reminderMinutes = 15
  @State private var editingBreakIndex: Int?
  @State private var editingLesson: LessonScheduleTemplate.LessonSlot?
  @State private var showingLessonEditor = false
  @State private var saveAsTemplate = false
  @State private var showingPresets = false
  @State private var showingSavedTemplates = false
  @State private var showingImportExport = false
  
  private let weekdays = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
  private let reminderOptions = [5, 10, 15, 30, 60]
  
  var body: some View {
    NavigationView {
      Form {
        quickActionsSection
        templateNameSection
        scheduleSettingsSection
        activeDaysSection
        lessonsSection
        breaksSection
        categorySection
        reminderSection
        summerExclusionSection
        saveTemplateSection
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
      .sheet(isPresented: $showingLessonEditor) {
        if let index = template.lessons.firstIndex(where: { $0.id == editingLesson?.id }) {
          EditLessonView(lesson: $template.lessons[index])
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
    }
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
  
  private var canCreate: Bool {
    !template.name.isEmpty && !template.lessons.isEmpty && selectedCategoryId != nil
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
  
  private var activeDaysSection: some View {
    Section(header: Text("Active Days")) {
      HStack(spacing: 8) {
        ForEach(1...7, id: \.self) { day in
          DayChip(
            label: weekdays[day - 1],
            isSelected: template.activeDays.contains(day)
          )
          .onTapGesture {
            if template.activeDays.contains(day) {
              template.activeDays.remove(day)
            } else {
              template.activeDays.insert(day)
            }
          }
        }
      }
    }
  }
  
  private var lessonsSection: some View {
    Section(header: Text("Lessons")) {
      ForEach(template.lessons.indices, id: \.self) { index in
        HStack {
          VStack(alignment: .leading, spacing: 4) {
            Text(template.lessons[index].title)
              .font(.body)
            
            let time = template.calculateLessonTime(position: template.lessons[index].position)
            let timeString = formatTimeRange(start: time.start, end: time.end)
            Text(timeString)
              .font(.caption)
              .foregroundColor(.secondary)
            
            if let location = template.lessons[index].location, !location.isEmpty {
              Text(location)
                .font(.caption2)
                .foregroundColor(.secondary)
            }
          }
          .contentShape(Rectangle())
          .onTapGesture {
            editingLesson = template.lessons[index]
            showingLessonEditor = true
          }
          
          Spacer()
          
          Button(action: {
            template.lessons.remove(at: index)
            reindexLessons()
          }) {
            Image(systemName: "trash")
              .foregroundColor(.red)
          }
        }
      }
      
      Button("Add Lesson") {
        addLesson()
      }
    }
  }
  
  private var breaksSection: some View {
    Section(header: Text("Breaks (minutes after each lesson)")) {
      ForEach(0..<max(1, template.lessons.count), id: \.self) { index in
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
      
      if template.breaks.count < template.lessons.count {
        Button("Add Break") {
          template.breaks.append(10)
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
  
  private func addLesson() {
    let newLesson = LessonScheduleTemplate.LessonSlot(
      id: UUID(),
      position: template.lessons.count,
      title: "Lesson \(template.lessons.count + 1)",
      location: nil
    )
    
    template.lessons.append(newLesson)
    
    if template.breaks.count < template.lessons.count {
      template.breaks.append(10)
    }
  }
  
  private func reindexLessons() {
    for (index, _) in template.lessons.enumerated() {
      template.lessons[index].position = index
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
                Text("\(template.lessons.count) lessons • \(template.lessonDurationMinutes) min")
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
