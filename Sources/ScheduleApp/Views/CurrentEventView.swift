import SwiftUI

struct CurrentEventView: View {
  let occurrence: EventOccurrence
  let category: Category?
  let now: Date
  let showProgressBar: Bool
  
  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      headerRow
      
      if showProgressBar && isEventActive {
        progressBar
      }
      
      timeRow
    }
    .padding()
    .background(categoryColor.opacity(0.1))
    .cornerRadius(12)
  }
  
  private var headerRow: some View {
    HStack {
      if let category = category {
        Image(systemName: category.icon)
          .foregroundColor(categoryColor)
      }
      
      Text(occurrence.title)
        .font(.headline)
        .foregroundColor(.primary)
      
      Spacer()
      
      if isEventActive {
        Text("In Progress")
          .font(.caption)
          .foregroundColor(.white)
          .padding(.horizontal, 8)
          .padding(.vertical, 4)
          .background(categoryColor)
          .cornerRadius(8)
      }
    }
  }
  
  private var progressBar: some View {
    VStack(alignment: .leading, spacing: 4) {
      HStack {
        Text(timeElapsedFormatted)
          .font(.caption2)
          .foregroundColor(.secondary)
        
        Spacer()
        
        Text(timeRemainingFormatted)
          .font(.caption2)
          .foregroundColor(.secondary)
      }
      
      GeometryReader { geometry in
        ZStack(alignment: .leading) {
          Rectangle()
            .fill(Color.gray.opacity(0.2))
            .frame(height: 6)
            .cornerRadius(3)
          
          Rectangle()
            .fill(categoryColor)
            .frame(width: geometry.size.width * CGFloat(progress), height: 6)
            .cornerRadius(3)
        }
      }
      .frame(height: 6)
    }
  }
  
  private var timeRow: some View {
    HStack {
      Image(systemName: "clock")
        .font(.caption)
        .foregroundColor(.secondary)
      
      Text("\(formatTime(occurrence.occurrenceDate)) - \(formatTime(occurrence.endDate))")
        .font(.caption)
        .foregroundColor(.secondary)
      
      if let location = occurrence.location, !location.isEmpty {
        Spacer()
        Image(systemName: "location.fill")
          .font(.caption)
          .foregroundColor(.secondary)
        Text(location)
          .font(.caption)
          .foregroundColor(.secondary)
          .lineLimit(1)
      }
    }
  }
  
  private var categoryColor: Color {
    guard let category = category else { return .blue }
    return Color(hex: category.colorHex)
  }
  
  private var isEventActive: Bool {
    now >= occurrence.occurrenceDate && now <= occurrence.endDate
  }
  
  private var progress: Double {
    guard isEventActive else { return 0 }
    
    let total = occurrence.endDate.timeIntervalSince(occurrence.occurrenceDate)
    let elapsed = now.timeIntervalSince(occurrence.occurrenceDate)
    
    return min(max(elapsed / total, 0), 1)
  }
  
  private var timeElapsedFormatted: String {
    guard isEventActive else { return "" }
    
    let elapsed = Int(now.timeIntervalSince(occurrence.occurrenceDate) / 60)
    return "\(elapsed)m elapsed"
  }
  
  private var timeRemainingFormatted: String {
    guard isEventActive else { return "" }
    
    let remaining = Int(occurrence.endDate.timeIntervalSince(now) / 60)
    return "\(remaining)m left"
  }
  
  private func formatTime(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.timeStyle = .short
    return formatter.string(from: date)
  }
}
