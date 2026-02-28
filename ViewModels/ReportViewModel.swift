import SwiftUI

@MainActor
class ReportViewModel: ObservableObject {
    
    func generateFeedback(for metrics: Metrics) -> String {
        var feedback = "Great job finishing your session! "
        
        if metrics.isPaceOptimal {
            feedback += "Your speaking pace is right in the sweet spot. "
        } else if metrics.paceWPM > 160 {
            feedback += "You spoke a bit fast. Try taking a deep breath between sentences next time. "
        } else {
            feedback += "Your pace was quite relaxed. You can afford to add a bit more energy. "
        }
        
        if metrics.clarityScore >= 80 {
            feedback += "Your clarity was excellent, making you easy to follow. "
        } else {
            feedback += "Remember to enunciate and embrace pauses to boost clarity even more. "
        }
        
        if metrics.voiceStability < 50.0 {
            feedback += "Your voice showed great stability and control."
        } else {
            feedback += "Try to maintain a steady volume to project confidence."
        }
        
        return feedback
    }
}
