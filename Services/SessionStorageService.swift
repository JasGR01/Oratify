import Foundation

class SessionStorageService: @unchecked Sendable {
    static let shared = SessionStorageService()
    
    private let fileName = "sessions.json"
    
    func saveSession(_ session: Session) {
        var sessions = loadSessions()
        sessions.append(session)
        saveSessions(sessions)
    }
    
    func loadSessions() -> [Session] {
        guard let url = getDocumentsDirectory()?.appendingPathComponent(fileName),
              let data = try? Data(contentsOf: url),
              let sessions = try? JSONDecoder().decode([Session].self, from: data) else {
            return []
        }
        return sessions
    }
    
    private func saveSessions(_ sessions: [Session]) {
        guard let url = getDocumentsDirectory()?.appendingPathComponent(fileName),
              let data = try? JSONEncoder().encode(sessions) else { return }
        try? data.write(to: url)
    }
    
    private func getDocumentsDirectory() -> URL? {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
    }
}
