import Foundation

enum PresentationType: String, Codable, CaseIterable, Identifiable {
    case academic = "Academic"
    case interview = "Interview"
    case competition = "Competition"
    case general = "General Practice"
    
    var id: String { rawValue }
    
    var iconName: String {
        switch self {
        case .academic: return "graduationcap.fill"
        case .interview: return "briefcase.fill"
        case .competition: return "trophy.fill"
        case .general: return "person.wave.2.fill"
        }
    }
    
    var description: String {
        switch self {
        case .academic: return "Research, lectures, and academic presentations."
        case .interview: return "Job interviews, Q&A, and professional pitching."
        case .competition: return "Pitch decks, hackathons, and structured speaking."
        case .general: return "Casual practice to improve pace and clarity."
        }
    }
}
