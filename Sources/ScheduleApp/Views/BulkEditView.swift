import SwiftUI

struct BulkEditView: View {
  @EnvironmentObject private var store: EventStore
  @Environment(\.dismiss) private var dismiss
  
  @State private var searchTitle = ""
  @State private var matchingEvents: [Event] = []
  @State private var newTitle = ""
  @State private var newLocation = ""
  @State private var newDuration = 45
  @State private var changeTitle = false
  @State private var changeLocation = false
  @State private var changeDuration = false
  
  var body: some View {
    NavigationView {
      Form {
        searchSection
        
        if !matchingEvents.isEmpty {
          previewSection
          changesSection
        }
      }
      .navigationTitle("Bulk Edit")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .navigationBarLeading) {
          Button("Cancel") {
            dismiss()
          }
        }
        ToolbarItem(placement: .navigationBarTrailing) {
          Button("Apply") {
            applyChanges()
          }
          .disabled(matchingEvents.isEmpty || !hasChanges)
        }
      }
    }
  }
  
  private var searchSection: some View {
    Section(header: Text("Find Events")) {
      HStack {
        TextField("Event title", text: $searchTitle)
        
        Button("Search") {
          findMatching()
        }
        .disabled(searchTitle.isEmpty)
      }
      
      if !matchingEvents.isEmpty {
        Text("Found \(matchingEvents.count) event(s)")
          .font(.caption)
          .foregroundColor(.secondary)
      }
    }
  }
  
  private var previewSection: some View {
    Section(header: Text("Matching Events")) {
      ForEach(matchingEvents.prefix(5)) { event in
        VStack(alignment: .leading, spacing: 4) {
          Text(event.title)
            .font(.body)
          Text("\(event.durationMinutes) min")
            .font(.caption)
            .foregroundColor(.secondary)
          if let location = event.location {
            Text(location)
              .font(.caption2)
              .foregroundColor(.secondary)
          }
        }
      }
      
      if matchingEvents.count > 5 {
        Text("+ \(matchingEvents.count - 5) more")
          .font(.caption)
          .foregroundColor(.secondary)
      }
    }
  }
  
  private var changesSection: some View {
    Section(header: Text("Changes to Apply")) {
      Toggle("Change Title", isOn: $changeTitle)
      if changeTitle {
        TextField("New title", text: $newTitle)
          .padding(.leading)
      }
      
      Toggle("Change Location", isOn: $changeLocation)
      if changeLocation {
        TextField("New location", text: $newLocation)
          .padding(.leading)
      }
      
      Toggle("Change Duration", isOn: $changeDuration)
      if changeDuration {
        Stepper(value: $newDuration, in: 30...240, step: 5) {
          HStack {
            Text("Duration")
            Spacer()
            Text("\(newDuration) min")
              .foregroundColor(.secondary)
          }
        }
        .padding(.leading)
      }
    }
  }
  
  private var hasChanges: Bool {
    (changeTitle && !newTitle.isEmpty) || changeLocation || changeDuration
  }
  
  private func findMatching() {
    matchingEvents = store.events.filter { $0.title == searchTitle }
    
    if let first = matchingEvents.first {
      newTitle = first.title
      newLocation = first.location ?? ""
      newDuration = first.durationMinutes
    }
  }
  
  private func applyChanges() {
    guard !searchTitle.isEmpty else { return }
    
    store.bulkUpdateEvents(matching: searchTitle) { event in
      if changeTitle && !newTitle.isEmpty {
        event.title = newTitle
      }
      if changeLocation {
        event.location = newLocation.isEmpty ? nil : newLocation
      }
      if changeDuration {
        event.durationMinutes = newDuration
      }
    }
    
    dismiss()
  }
}
