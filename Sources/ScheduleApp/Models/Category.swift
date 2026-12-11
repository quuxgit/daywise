import Foundation

struct Category: Identifiable, Codable, Equatable, Hashable {
  var id: UUID
  var name: String
  var colorHex: String
  var icon: String
  
  static let defaultCategories: [Category] = [
    Category(id: UUID(), name: "Work", colorHex: "#3B82F6", icon: "briefcase.fill"),
    Category(id: UUID(), name: "Study", colorHex: "#10B981", icon: "book.fill"),
    Category(id: UUID(), name: "Personal", colorHex: "#F59E0B", icon: "person.fill"),
    Category(id: UUID(), name: "Sport", colorHex: "#EF4444", icon: "figure.run")
  ]
}
