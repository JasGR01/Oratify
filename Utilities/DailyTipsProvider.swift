import Foundation

class DailyTipsProvider: @unchecked Sendable {
    static let shared = DailyTipsProvider()
    
    private let tips = [
        "Take a deep breath before you start speaking to calm your nerves.",
        "Use pauses effectively to emphasize key points.",
        "Maintain eye contact with your audience to build connection.",
        "Speak clearly and at a moderate pace to ensure your message is understood.",
        "Stand tall and use open body language to project confidence.",
        "Practice your presentation multiple times to build familiarity.",
        "Focus on your message, not your mistakes. Everyone stumbles occasionally.",
        "Hydrate well before presenting to keep your voice clear."
    ]
    
  
    func getDailyTip() -> String {
        let calendar = Calendar.current
        let dayOfYear = calendar.ordinality(of: .day, in: .year, for: Date()) ?? 1
        let index = dayOfYear % tips.count
        return tips[index]
    }
}
