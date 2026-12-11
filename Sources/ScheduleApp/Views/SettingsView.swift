import SwiftUI

struct SettingsView: View {
  @EnvironmentObject private var store: EventStore
  @State private var showingCategoryManager = false
  
  var body: some View {
    Form {
      generalSection
      displayOptionsSection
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
  
  private var displayOptionsSection: some View {
    Section(header: Text("Display Options")) {
      Toggle("Show Current Event Card", isOn: Binding(
        get: { store.settings.showCurrentEventCard },
        set: { newValue in
          store.settings.showCurrentEventCard = newValue
          store.saveSettings()
        }
      ))
      
      if store.settings.showCurrentEventCard {
        Toggle("Show Progress Bar", isOn: Binding(
          get: { store.settings.showProgressBar },
          set: { newValue in
            store.settings.showProgressBar = newValue
            store.saveSettings()
          }
        ))
        .padding(.leading)
      }
      
      Toggle("Show Clock in Widget", isOn: Binding(
        get: { store.settings.showClock },
        set: { newValue in
          store.settings.showClock = newValue
          store.saveSettings()
        }
      ))
      
      Toggle("Show Weekday in Widget", isOn: Binding(
        get: { store.settings.showWeekday },
        set: { newValue in
          store.settings.showWeekday = newValue
          store.saveSettings()
        }
      ))
      
      Toggle("Show Next Event Badge", isOn: Binding(
        get: { store.settings.showNextEvent },
        set: { newValue in
          store.settings.showNextEvent = newValue
          store.saveSettings()
        }
      ))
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
        Text(appVersion)
          .foregroundColor(.secondary)
      }
      
      HStack {
        Text("Build")
        Spacer()
        Text(buildNumber)
          .foregroundColor(.secondary)
      }
      
      HStack {
        Text("Author")
        Spacer()
        Text("quuxgit")
          .foregroundColor(.secondary)
      }
      
      Link(destination: URL(string: "https://github.com/quuxgit/daywise")!) {
        HStack {
          Text("GitHub Repository")
          Spacer()
          Image(systemName: "arrow.up.right.square")
            .font(.caption)
            .foregroundColor(.blue)
        }
      }
    }
  }
  
  private var appVersion: String {
    Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "2.0"
  }
  
  private var buildNumber: String {
    Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
  }
}
