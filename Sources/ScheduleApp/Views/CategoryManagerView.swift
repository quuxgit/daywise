import SwiftUI

struct CategoryManagerView: View {
  @EnvironmentObject private var store: EventStore
  @Environment(\.dismiss) private var dismiss
  @State private var showingAddCategory = false
  @State private var editingCategory: Category?
  @State private var errorMessage: String?
  
  var body: some View {
    NavigationView {
      List {
        ForEach(store.categories) { category in
          CategoryRowView(category: category)
            .onTapGesture {
              editingCategory = category
            }
            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
              Button(role: .destructive) {
                deleteCategory(category)
              } label: {
                Label("Delete", systemImage: "trash")
              }
            }
        }
      }
      .navigationTitle("Categories")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .navigationBarLeading) {
          Button("Done") {
            dismiss()
          }
        }
        ToolbarItem(placement: .navigationBarTrailing) {
          Button {
            showingAddCategory = true
          } label: {
            Image(systemName: "plus")
          }
        }
      }
      .sheet(isPresented: $showingAddCategory) {
        EditCategoryView(category: nil)
      }
      .sheet(item: $editingCategory) { category in
        EditCategoryView(category: category)
      }
      .alert("Error", isPresented: Binding(
        get: { errorMessage != nil },
        set: { if !$0 { errorMessage = nil } }
      )) {
        Button("OK") {
          errorMessage = nil
        }
      } message: {
        if let error = errorMessage {
          Text(error)
        }
      }
    }
  }
  
  private func deleteCategory(_ category: Category) {
    do {
      try store.deleteCategory(category)
    } catch {
      errorMessage = error.localizedDescription
    }
  }
}

struct CategoryRowView: View {
  let category: Category
  
  var body: some View {
    HStack(spacing: 12) {
      Image(systemName: category.icon)
        .font(.title3)
        .foregroundColor(Color(hex: category.colorHex))
        .frame(width: 32)
      
      Text(category.name)
        .font(.body)
      
      Spacer()
      
      Circle()
        .fill(Color(hex: category.colorHex))
        .frame(width: 24, height: 24)
    }
    .padding(.vertical, 4)
  }
}

struct EditCategoryView: View {
  @EnvironmentObject private var store: EventStore
  @Environment(\.dismiss) private var dismiss
  
  let category: Category?
  
  @State private var name: String
  @State private var colorHex: String
  @State private var icon: String
  @State private var showingIconPicker = false
  
  init(category: Category?) {
    self.category = category
    _name = State(initialValue: category?.name ?? "")
    _colorHex = State(initialValue: category?.colorHex ?? "#3B82F6")
    _icon = State(initialValue: category?.icon ?? "circle.fill")
  }
  
  var body: some View {
    NavigationView {
      Form {
        Section {
          TextField("Name", text: $name)
        }
        
        Section(header: Text("Icon")) {
          Button {
            showingIconPicker = true
          } label: {
            HStack {
              Image(systemName: icon)
                .font(.title2)
                .foregroundColor(Color(hex: colorHex))
              Text("Choose Icon")
              Spacer()
              Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
            }
          }
          .foregroundColor(.primary)
        }
        
        Section(header: Text("Color")) {
          ColorPicker("Color", selection: Binding(
            get: { Color(hex: colorHex) },
            set: { colorHex = $0.toHex() }
          ))
        }
        
        Section {
          HStack(spacing: 12) {
            Image(systemName: icon)
              .font(.title)
              .foregroundColor(Color(hex: colorHex))
            Text(name.isEmpty ? "Preview" : name)
              .font(.headline)
          }
          .frame(maxWidth: .infinity)
          .padding()
        }
      }
      .navigationTitle(category == nil ? "New Category" : "Edit Category")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .navigationBarLeading) {
          Button("Cancel") {
            dismiss()
          }
        }
        ToolbarItem(placement: .navigationBarTrailing) {
          Button("Save") {
            saveCategory()
          }
          .disabled(name.isEmpty)
        }
      }
      .sheet(isPresented: $showingIconPicker) {
        IconPickerView(selectedIcon: $icon)
      }
    }
  }
  
  private func saveCategory() {
    if let existing = category {
      let updated = Category(
        id: existing.id,
        name: name,
        colorHex: colorHex,
        icon: icon
      )
      store.updateCategory(updated)
    } else {
      let new = Category(
        id: UUID(),
        name: name,
        colorHex: colorHex,
        icon: icon
      )
      store.addCategory(new)
    }
    dismiss()
  }
}

struct IconPickerView: View {
  @Environment(\.dismiss) private var dismiss
  @Binding var selectedIcon: String
  
  private let icons = [
    "briefcase.fill", "book.fill", "person.fill", "figure.run",
    "heart.fill", "star.fill", "calendar", "clock.fill",
    "phone.fill", "envelope.fill", "house.fill", "car.fill",
    "cart.fill", "gift.fill", "gamecontroller.fill", "music.note",
    "film.fill", "camera.fill", "paintbrush.fill", "pencil",
    "flag.fill", "bookmark.fill", "tag.fill", "folder.fill",
    "paperplane.fill", "tray.fill", "archivebox.fill", "doc.fill",
    "lightbulb.fill", "moon.fill", "sun.max.fill", "cloud.fill",
    "bolt.fill", "wind", "drop.fill", "leaf.fill"
  ]
  
  private let columns = Array(repeating: GridItem(.flexible()), count: 5)
  
  var body: some View {
    NavigationView {
      ScrollView {
        LazyVGrid(columns: columns, spacing: 20) {
          ForEach(icons, id: \.self) { icon in
            Button {
              selectedIcon = icon
              dismiss()
            } label: {
              Image(systemName: icon)
                .font(.title)
                .foregroundColor(selectedIcon == icon ? .blue : .primary)
                .frame(width: 50, height: 50)
                .background(
                  selectedIcon == icon
                    ? Color.blue.opacity(0.2)
                    : Color.gray.opacity(0.1)
                )
                .cornerRadius(8)
            }
          }
        }
        .padding()
      }
      .navigationTitle("Choose Icon")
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
}
