import Foundation

struct EventLayoutInfo {
  let occurrence: EventOccurrence
  let slotIndex: Int
  let columnCount: Int
}

final class OverlapLayoutService {
  static func layoutOccurrences(_ occurrences: [EventOccurrence]) -> [EventLayoutInfo] {
    guard !occurrences.isEmpty else { return [] }
    
    let sorted = occurrences.sorted { $0.occurrenceDate < $1.occurrenceDate }
    var clusters: [[EventOccurrence]] = []
    
    for occurrence in sorted {
      var addedToCluster = false
      
      for i in 0..<clusters.count {
        if clusters[i].contains(where: { overlaps($0, occurrence) }) {
          clusters[i].append(occurrence)
          addedToCluster = true
          break
        }
      }
      
      if !addedToCluster {
        clusters.append([occurrence])
      }
    }
    
    var mergedClusters: [[EventOccurrence]] = []
    for cluster in clusters {
      var merged = false
      for i in 0..<mergedClusters.count {
        if hasTransitiveOverlap(cluster, mergedClusters[i]) {
          mergedClusters[i].append(contentsOf: cluster)
          merged = true
          break
        }
      }
      if !merged {
        mergedClusters.append(cluster)
      }
    }
    
    var keepMerging = true
    while keepMerging {
      keepMerging = false
      for i in 0..<mergedClusters.count {
        for j in (i+1)..<mergedClusters.count {
          if hasTransitiveOverlap(mergedClusters[i], mergedClusters[j]) {
            mergedClusters[i].append(contentsOf: mergedClusters[j])
            mergedClusters.remove(at: j)
            keepMerging = true
            break
          }
        }
        if keepMerging { break }
      }
    }
    
    var result: [EventLayoutInfo] = []
    
    for cluster in mergedClusters {
      let clusterSorted = cluster.sorted { $0.occurrenceDate < $1.occurrenceDate }
      var slots: [(occurrence: EventOccurrence, slot: Int)] = []
      
      for occurrence in clusterSorted {
        var slotIndex = 0
        while slots.contains(where: { $0.slot == slotIndex && overlaps($0.occurrence, occurrence) }) {
          slotIndex += 1
        }
        slots.append((occurrence, slotIndex))
      }
      
      let maxSlot = slots.map { $0.slot }.max() ?? 0
      let columnCount = maxSlot + 1
      
      for (occurrence, slot) in slots {
        result.append(EventLayoutInfo(occurrence: occurrence, slotIndex: slot, columnCount: columnCount))
      }
    }
    
    return result
  }
  
  private static func overlaps(_ a: EventOccurrence, _ b: EventOccurrence) -> Bool {
    return a.occurrenceDate < b.endDate && b.occurrenceDate < a.endDate
  }
  
  private static func hasTransitiveOverlap(_ clusterA: [EventOccurrence], _ clusterB: [EventOccurrence]) -> Bool {
    for a in clusterA {
      for b in clusterB {
        if overlaps(a, b) {
          return true
        }
      }
    }
    return false
  }
}
