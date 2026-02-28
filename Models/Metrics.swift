import Foundation

struct Metrics: Codable, Hashable {
    let paceWPM: Double
    let fillerWordsCount: Int
    let clarityScore: Double
    let voiceStability: Double
    
    var isPaceOptimal: Bool {
        return paceWPM >= 120 && paceWPM <= 160
    }
}
