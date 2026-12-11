import SwiftUI

struct EventDetailView: View {
  @EnvironmentObject private var store: EventStore
  @Environment(\.dismiss) private var dismiss
  let occurrence: EventOccurrence
  
  private var category: Category? {
    store.category(for: occurrence.categoryId)
  }
  
  private var event: Event? {
    store.events.first { $0.id == occurrence.eventId }
  }
  
  var body: some View {
    NavigationView {
      List {
        Section {
          HStack {
            if let category = category {
              Image(systemName: category.icon)
                .foregroundColor(Color(hex: category.colorHex))
            }
            Text(occurrence.title)
              .font(.title3)
              .fontWeight(.semibold)
          }
        }
        
        Section {
          HStack {
            Image(systemName: "clock")
            VStack(alignment: .leading, spacing: 4) {
              Text(dateString(for: occurrence.occurrenceDate))
              Text("\(timeString(for: occurrence.occurrenceDate)) - \(timeString(for: occurrence.endDate))")
                .foregroundColor(.secondary)
            }
          }
          
          if let location = occurrence.location, !location.isEmpty {
            HStack {
              Image(systemName: "location")
              Text(location)
            }
          }
          
          if let category = category {
            HStack {
              Image(systemName: "tag")
              Text(category.name)
            }
          }
        }
        
        if let notes = occurrence.notes, !notes.isEmpty {
          Section(header: Text("Notes")) {
            Text(notes)
          }
        }
        
        if let event = event {
          Section {
            Button(role: .destructive) {
              store.delete(event)
              dismiss()
            } label: {
              HStack {
                Image(systemName: "trash")
                Text("Delete Event")
              }
            }
          }
        }
      }
      .navigationTitle("Event Details")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .navigationBarTrailing) {
          Button("Done") {
            dismiss()
          }
        }
      }
    }
  }
  
  private func dateString(for date: Date) -> String {
    let formatter = DateFormatter()
    formatter.dateStyle = .long
    return formatter.string(from: date)
  }
  
  private func timeString(for date: Date) -> String {
    let formatter = DateFormatter()
    formatter.timeStyle = .short
    return formatter.string(from: date)
  }
}
