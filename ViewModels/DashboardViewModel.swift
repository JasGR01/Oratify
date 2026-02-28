import SwiftUI

@MainActor
class DashboardViewModel: ObservableObject {
    @Published var lastSession: Session?
    @Published var trendMessage: String?
    @Published var dailyTip: String = ""
    
    func loadData() {
        let sessions = SessionStorageService.shared.loadSessions()
        let sortedSessions = sessions.sorted(by: { $0.date > $1.date })
        
        lastSession = sortedSessions.first
        
        if sortedSessions.count >= 2 {
            let latest = sortedSessions[0]
            let previous = sortedSessions[1]
            
            if latest.metrics.fillerWordsCount < previous.metrics.fillerWordsCount {
                trendMessage = "Fillers are decreasing! ↘"
            } else if latest.metrics.clarityScore > previous.metrics.clarityScore {
                trendMessage = "Clarity is improving! ↗"
            } else if latest.metrics.isPaceOptimal && !previous.metrics.isPaceOptimal {
                trendMessage = "Pace is now in the sweet spot! ✓"
            } else if latest.metrics.voiceStability < previous.metrics.voiceStability {
                trendMessage = "Voice stability improved! ↘"
            } else {
                trendMessage = "Consistent practice pays off!"
            }
        } else {
            trendMessage = nil
        }
        
        dailyTip = DailyTipsProvider.shared.getDailyTip()
    }
}
