import Foundation
import AVFoundation

class MentorVoiceEngine: NSObject, AVSpeechSynthesizerDelegate, @unchecked Sendable {
    private let synthesizer = AVSpeechSynthesizer()

    var globalCooldown: TimeInterval = 3.5
    private var lastPromptTime: Date?

    private let perEventCooldown: TimeInterval = 8.0
    private var lastEventTime: [MentorEvent: Date] = [:]

    private var recentPhrases: [String] = []
    private let maxRecentPhrases = 2

    private var cachedVoice: AVSpeechSynthesisVoice?

    override init() {
        super.init()
        synthesizer.delegate = self
        cachedVoice = resolveVoice()
    }

    func prewarm() {
        let utterance = AVSpeechUtterance(string: " ")
        utterance.volume = 0.0
        utterance.rate = AVSpeechUtteranceMaximumSpeechRate
        utterance.voice = cachedVoice
        synthesizer.speak(utterance)
    }

    func speakPrompt(for event: MentorEvent) {
        let now = Date()

        if let last = lastPromptTime, now.timeIntervalSince(last) < globalCooldown { return }
        if let lastEvent = lastEventTime[event], now.timeIntervalSince(lastEvent) < perEventCooldown { return }
        if synthesizer.isSpeaking { return }

        let candidates = event.prompts.filter { !recentPhrases.contains($0) }
        guard let chosen = (candidates.isEmpty ? event.prompts : candidates).randomElement() else { return }

        recentPhrases.append(chosen)
        if recentPhrases.count > maxRecentPhrases { recentPhrases.removeFirst() }

        lastPromptTime = now
        lastEventTime[event] = now
        speak(chosen)
    }

    private func speak(_ text: String) {
        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.88
        utterance.pitchMultiplier = 0.92
        utterance.volume = 0.60
        utterance.voice = cachedVoice
        synthesizer.speak(utterance)
    }

    private func resolveVoice() -> AVSpeechSynthesisVoice? {
        let voices = AVSpeechSynthesisVoice.speechVoices().filter { $0.language.hasPrefix("en") }
        if let premium = voices.first(where: { $0.quality == .premium }) { return premium }
        if let enhanced = voices.first(where: { $0.quality == .enhanced }) { return enhanced }
        return AVSpeechSynthesisVoice(language: "en-US")
    }

    var isSpeaking: Bool { synthesizer.isSpeaking }

    func stopIfSpeaking() {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
    }

    func isWithinSafeSpeakingWindow(elapsedTime: TimeInterval, totalDuration: TimeInterval) -> Bool {
        let buffer: TimeInterval = 5.0
        return elapsedTime > buffer && (totalDuration - elapsedTime) > buffer
    }
}
