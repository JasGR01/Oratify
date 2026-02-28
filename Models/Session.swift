import Foundation

struct Session: Identifiable, Codable, Hashable {
    let id: UUID
    let date: Date
    let title: String?
    let type: PresentationType
    let targetDuration: TimeInterval
    let actualDuration: TimeInterval
    let metrics: Metrics
    
    var durationFormatted: String {
        let minutes = Int(actualDuration) / 60
        let seconds = Int(actualDuration) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
