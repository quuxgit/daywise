import SwiftUI

struct SettingsView: View {
  @EnvironmentObject private var store: EventStore
  @State private var showingCategoryManager = false
  
  var body: some View {
    Form {
      generalSection
      scheduleDisplaySection
      categoriesSection
      aboutSection
    }
    .navigationTitle("Settings")
    .navigationBarTitleDisplayMode(.inline)
    .sheet(isPresented: $showingCategoryManager) {
      CategoryManagerView()
    }
  }
  
  private var generalSection: some View {
    Section(header: Text("General")) {
      Picker("First day of week", selection: Binding(
        get: { store.settings.firstDayOfWeek },
        set: { newValue in
          store.settings.firstDayOfWeek = newValue
          store.saveSettings()
        }
      )) {
        Text("Monday").tag(1)
        Text("Sunday").tag(7)
      }
      
      Picker("Theme", selection: Binding(
        get: { store.settings.themeMode },
        set: { newValue in
          store.settings.themeMode = newValue
          store.saveSettings()
        }
      )) {
        ForEach(AppSettings.ThemeMode.allCases, id: \.self) { mode in
          Text(mode.rawValue).tag(mode)
        }
      }
    }
  }
  
  private var scheduleDisplaySection: some View {
    Section(header: Text("Schedule Display")) {
      Picker("Start hour", selection: Binding(
        get: { store.settings.startHour },
        set: { newValue in
          store.settings.startHour = newValue
          store.saveSettings()
        }
      )) {
        ForEach(0...23, id: \.self) { hour in
          Text(String(format: "%02d:00", hour)).tag(hour)
        }
      }
      
      Picker("End hour", selection: Binding(
        get: { store.settings.endHour },
        set: { newValue in
          store.settings.endHour = newValue
          store.saveSettings()
        }
      )) {
        ForEach(0...23, id: \.self) { hour in
          Text(String(format: "%02d:00", hour)).tag(hour)
        }
      }
    }
  }
  
  private var categoriesSection: some View {
    Section(header: Text("Categories")) {
      Button {
        showingCategoryManager = true
      } label: {
        HStack {
          Text("Manage Categories")
          Spacer()
          Image(systemName: "chevron.right")
            .font(.caption)
            .foregroundColor(.secondary)
        }
      }
      .foregroundColor(.primary)
    }
  }
  
  private var aboutSection: some View {
    Section(header: Text("About")) {
      HStack {
        Text("Version")
        Spacer()
        Text("2.0")
          .foregroundColor(.secondary)
      }
      
      HStack {
        Text("App")
        Spacer()
        Text("Daywise")
          .foregroundColor(.secondary)
      }
    }
  }
}
