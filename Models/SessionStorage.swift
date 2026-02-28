import Foundation

struct PracticeSession: Codable {
    let date: Date
    let duration: Int
    let pace: Double
    let confidenceScore: Double
}

@MainActor
class SessionStorage: ObservableObject {
    static let shared = SessionStorage()
    
    @Published var sessions: [PracticeSession] = []
    private let storageKey = "PracticeSessions_Key"
    
    private init() {
        loadSessions()
    }
    
    func loadSessions() {
        if let data = UserDefaults.standard.data(forKey: storageKey) {
            do {
                sessions = try JSONDecoder().decode([PracticeSession].self, from: data)
            } catch {
                print("Failed to load sessions: \(error)")
                sessions = []
            }
        }
    }
    
    func saveSession(_ session: PracticeSession) {
        sessions.append(session)
        save()
    }
    
    private func save() {
        do {
            let data = try JSONEncoder().encode(sessions)
            UserDefaults.standard.set(data, forKey: storageKey)
        } catch {
            print("Failed to save sessions: \(error)")
        }
    }
    
    var totalSessions: Int {
        sessions.count
    }
    
    var averagePace: Double {
        guard !sessions.isEmpty else { return 0 }
        let totalPace = sessions.map { $0.pace }.reduce(0, +)
        return totalPace / Double(sessions.count)
    }
    
    var lastSessionScore: Double {
        sessions.last?.confidenceScore ?? 0
    }
}
