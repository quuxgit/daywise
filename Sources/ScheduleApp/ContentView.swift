import SwiftUI

struct ContentView: View {
  @EnvironmentObject private var store: EventStore
  @State private var showingAdd = false

  var body: some View {
    NavigationView {
      List {
        Section(header: Text("События сегодня")) {
          let today = store.eventsForToday()
          if today.isEmpty {
            Text("Нет событий на сегодня")
              .foregroundColor(.secondary)
          } else {
            ForEach(today) { event in
              HStack {
                VStack(alignment: .leading) {
                  Text(event.title)
                    .font(.headline)
                  Text(event.timeString)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                }
                Spacer()
                Text(event.type.rawValue)
                  .font(.caption2)
                  .padding(4)
                  .background(Color.blue.opacity(0.15))
                  .cornerRadius(4)
              }
            }
            .onDelete(perform: delete)
          }
        }

        Section(header: Text("Все события")) {
          ForEach(store.events) { event in
            HStack {
              Text(event.dayName)
              Text(event.timeString)
              Text(event.title)
              Spacer()
              Text(event.type.rawValue)
                .font(.caption2)
                .foregroundColor(.gray)
            }
          }
          .onDelete(perform: delete)
        }
      }
      .navigationTitle("Расписание")
      .toolbar {
        ToolbarItem(placement: .navigationBarTrailing) {
          Button { showingAdd = true } label: { Image(systemName: "plus") }
        }
      }
      .sheet(isPresented: $showingAdd) {
        AddEventView()
      }
    }
  }

  private func delete(at offsets: IndexSet) {
    let events = store.events
    offsets.map { events[$0] }.forEach(store.delete)
  }
}