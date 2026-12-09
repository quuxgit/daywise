import SwiftUI

struct AddEventView: View {
  @EnvironmentObject private var store: EventStore
  @Environment(\.dismiss) private var dismiss

  @State private var title = ""
  @State private var dayOfWeek = 1
  @State private var hour = 9
  @State private var minute = 0
  @State private var type: Event.EventType = .school

  let days = ["Понедельник", "Вторник", "Среда", "Четверг", "Пятница", "Суббота", "Воскресенье"]

  var body: some View {
    NavigationView {
      Form {
        Section(header: Text("Название")) {
          TextField("Например: Математика", text: $title)
        }
        Section(header: Text("День недели")) {
          Picker("День", selection: $dayOfWeek) {
            ForEach(1...7, id: \.self) { index in
              Text(days[index - 1]).tag(index)
            }
          }
          .pickerStyle(.wheel)
        }
        Section(header: Text("Время")) {
          DatePicker("Время", selection: Binding(
            get: { Calendar.current.date(from: DateComponents(hour: hour, minute: minute)) ?? Date() },
            set: { newDate in
              let comps = Calendar.current.dateComponents([.hour, .minute], from: newDate)
              hour = comps.hour ?? 9
              minute = comps.minute ?? 0
            }
          ), displayedComponents: .hourAndMinute)
        }
        Section(header: Text("Тип")) {
          Picker("Тип", selection: $type) {
            ForEach(Event.EventType.allCases, id: \.self) { t in
              Text(t.rawValue).tag(t)
            }
          }
          .pickerStyle(.segmented)
        }
      }
      .navigationTitle("Новое событие")
      .toolbar {
        ToolbarItem(placement: .navigationBarTrailing) {
          Button("Готово") {
            let event = Event(id: UUID(), title: title, dayOfWeek: dayOfWeek, hour: hour, minute: minute, type: type)
            store.add(event)
            dismiss()
          }
          .disabled(title.isEmpty)
        }
      }
    }
  }
}