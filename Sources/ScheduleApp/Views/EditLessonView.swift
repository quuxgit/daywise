import SwiftUI

struct EditLessonView: View {
  @Binding var lesson: LessonScheduleTemplate.LessonSlot
  @Environment(\.dismiss) private var dismiss
  
  @State private var title: String
  @State private var location: String
  
  init(lesson: Binding<LessonScheduleTemplate.LessonSlot>) {
    self._lesson = lesson
    self._title = State(initialValue: lesson.wrappedValue.title)
    self._location = State(initialValue: lesson.wrappedValue.location ?? "")
  }
  
  var body: some View {
    NavigationView {
      Form {
        Section {
          TextField("Title", text: $title)
          TextField("Location (optional)", text: $location)
        }
      }
      .navigationTitle("Edit Lesson")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .navigationBarLeading) {
          Button("Cancel") {
            dismiss()
          }
        }
        ToolbarItem(placement: .navigationBarTrailing) {
          Button("Save") {
            lesson.title = title
            lesson.location = location.isEmpty ? nil : location
            dismiss()
          }
          .disabled(title.isEmpty)
        }
      }
    }
  }
}
