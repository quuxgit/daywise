import SwiftUI

struct SettingsView: View {
  var body: some View {
    List {
      Section(header: Text("Общее")) {
        Text("Версия 1.0")
        Text("Для джейлбрейкнутых устройств (TrollStore)")
      }
    }
    .navigationTitle("Настройки")
  }
}