import Foundation
import Combine
import AVFoundation

@MainActor
class FeedbackRouter: ObservableObject {
    @Published var currentTextSuggestion: String?

    let voiceEngine = MentorVoiceEngine()

    private var textClearTask: Task<Void, Never>?
    private var lastTextTime: Date?
    private let textCooldown: TimeInterval = 3.0

    func configure(intensity: GuidanceIntensity) {
        voiceEngine.globalCooldown = intensity.globalCooldown
    }

    func route(
        _ feedbackEvent: FeedbackEvent,
        strategy: FeedbackStrategy,
        delivery: DeliveryMode,
        intensity: GuidanceIntensity
    ) {
        guard strategy == .live else { return }

        guard intensity.allowedPriorities.contains(feedbackEvent.event.priority) else { return }

        switch delivery {
        case .voice:
            voiceEngine.speakPrompt(for: feedbackEvent.event)

        case .text:
            showTextSuggestion(feedbackEvent.message)

        case .hybrid:
            if feedbackEvent.event.priority == .high {
                if !voiceEngine.isSpeaking {
                    clearTextSuggestion()
                    voiceEngine.speakPrompt(for: feedbackEvent.event)
                }
            } else if !voiceEngine.isSpeaking && currentTextSuggestion == nil {
                showTextSuggestion(feedbackEvent.message)
            }
        }
    }

    func switchMode() {
        voiceEngine.stopIfSpeaking()
        clearTextSuggestion()
    }

    private func showTextSuggestion(_ message: String) {
        let now = Date()
        if let last = lastTextTime, now.timeIntervalSince(last) < textCooldown { return }
        lastTextTime = now

        textClearTask?.cancel()
        currentTextSuggestion = message

        textClearTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 1_800_000_000)
            guard !Task.isCancelled else { return }
            await MainActor.run {
                self?.currentTextSuggestion = nil
            }
        }
    }

    private func clearTextSuggestion() {
        textClearTask?.cancel()
        currentTextSuggestion = nil
        lastTextTime = nil
    }
}
