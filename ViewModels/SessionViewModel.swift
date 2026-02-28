import SwiftUI
import Combine

enum SessionState {
    case idle, waitingForPermissions, aligning, ready, running, finished
}

@MainActor
class SessionViewModel: ObservableObject {
    @Published var state: SessionState = .idle
    @Published var speechService = SpeechAnalysisService()

    let router = FeedbackRouter()

    @AppStorage("feedbackStrategy") private var strategyRaw: String = FeedbackStrategy.live.rawValue
    @AppStorage("deliveryMode")     private var deliveryRaw: String = DeliveryMode.voice.rawValue
    @AppStorage("guidanceIntensity") private var intensityRaw: String = GuidanceIntensity.balanced.rawValue

    private var feedbackStrategy: FeedbackStrategy { FeedbackStrategy(rawValue: strategyRaw) ?? .live }
    private var deliveryMode: DeliveryMode          { DeliveryMode(rawValue: deliveryRaw)     ?? .voice }
    private var guidanceIntensity: GuidanceIntensity { GuidanceIntensity(rawValue: intensityRaw) ?? .balanced }

    @Published var timeRemaining: TimeInterval
    private let targetDuration: TimeInterval
    private let faceService: LiveFaceAnalysisService

    private let eventPriority: [MentorEvent] = [
        .eyeContact, .headPosition, .volumeTooHigh, .lowVolume,
        .paceTooFast, .paceTooSlow, .extendedSilence, .highFillerUsage,
        .monotoneDelivery, .handMovement, .steadyImprovement
    ]

    private var eventTicks: [MentorEvent: Int] = [:]
    private var lastFillerCount = 0

    private var timerPublisher = Timer.publish(every: 0.5, on: .main, in: .common).autoconnect()
    private var cancellables = Set<AnyCancellable>()
    private var tickCount = 0

    init(duration: TimeInterval, faceService: LiveFaceAnalysisService) {
        self.timeRemaining = duration
        self.targetDuration = duration
        self.faceService = faceService
    }

    func startSession() {
        state = .ready

        router.configure(intensity: guidanceIntensity)

        if feedbackStrategy == .live && (deliveryMode == .voice || deliveryMode == .hybrid) {
            router.voiceEngine.prewarm()
        }

        speechService.startConfiguration { [weak self] in
            DispatchQueue.main.async {
                self?.state = .running
            }
        }

        timerPublisher
            .sink { [weak self] _ in
                guard let self = self, self.state == .running else { return }
                self.tickCount += 1

                if self.tickCount % 2 == 0 {
                    if self.timeRemaining > 0 {
                        self.timeRemaining -= 1
                    } else {
                        self.state = .finished
                        return
                    }
                }

                self.evaluateBehaviors()
            }
            .store(in: &cancellables)
    }

    func exitSessionEarly() {
        guard state != .finished else { return }
        state = .finished
        
        router.switchMode()
        speechService.stop()
        cancellables.removeAll()
    }

    private func evaluateBehaviors() {
        let elapsed = timeElapsed
        guard router.voiceEngine.isWithinSafeSpeakingWindow(elapsedTime: elapsed, totalDuration: targetDuration) else { return }

        let recentVols = speechService.recentVolumes
        let recentWPMs = speechService.recentWPMs

        update(.eyeContact,       condition: faceService.eyeContactConfidence < 0.65)
        update(.headPosition,     condition: !faceService.headCentered)
        update(.volumeTooHigh,    condition: recentVols.count >= 3 && recentVols.suffix(3).allSatisfy { $0 > -15 })
        update(.lowVolume,        condition: speechService.isSpeaking &&
                                             recentVols.count >= 3 && recentVols.suffix(3).allSatisfy { $0 < -40 })
        update(.paceTooFast,      condition: speechService.isSpeaking &&
                                             recentWPMs.count >= 3 && recentWPMs.suffix(3).allSatisfy { $0 > 180 })
        update(.paceTooSlow,      condition: speechService.isSpeaking &&
                                             recentWPMs.count >= 3 && recentWPMs.suffix(3).allSatisfy { $0 < 100 && $0 > 10 })
        update(.extendedSilence,  condition: !speechService.isSpeaking)

        let newFiller = speechService.fillerCount > lastFillerCount
        if newFiller { lastFillerCount = speechService.fillerCount }
        eventTicks[.highFillerUsage] = newFiller ? 2 : 0

        let mono = recentVols.count >= 5 && speechService.isSpeaking
        if mono, let hi = recentVols.suffix(5).max(), let lo = recentVols.suffix(5).min() {
            update(.monotoneDelivery, condition: (hi - lo) < 2.0)
        } else {
            eventTicks[.monotoneDelivery] = 0
        }

        update(.handMovement,       condition: faceService.bodyMovementLevel > 0.12)

        let anyIssue = eventPriority.dropLast().contains { (eventTicks[$0] ?? 0) > 0 }
        update(.steadyImprovement,  condition: !anyIssue && speechService.isSpeaking)

        let tickThreshold: Int
        switch guidanceIntensity {
        case .active:   tickThreshold = 1
        case .balanced: tickThreshold = 2
        case .minimal:  tickThreshold = 4
        }

        for event in eventPriority {
            let ticks = eventTicks[event] ?? 0
            if ticks >= tickThreshold {
                guard let chosen = event.prompts.randomElement() else { break }
                router.route(
                    FeedbackEvent(event: event, message: chosen),
                    strategy: feedbackStrategy,
                    delivery: deliveryMode,
                    intensity: guidanceIntensity
                )
                eventTicks = [:]
                return
            }
        }
    }

    private func update(_ event: MentorEvent, condition: Bool) {
        eventTicks[event] = condition ? (eventTicks[event, default: 0] + 1) : 0
    }

    func endSession() -> Metrics {
        let currentMetrics = Metrics(
            paceWPM: speechService.currentWPM,
            fillerWordsCount: speechService.fillerCount,
            clarityScore: speechService.clarityScore,
            voiceStability: speechService.voiceStability
        )

        guard state != .finished else {
            return currentMetrics
        }

        state = .finished
        router.switchMode()
        speechService.stop()
        cancellables.removeAll()

        return currentMetrics
    }

    var timeRemainingFormatted: String {
        let minutes = Int(max(timeRemaining, 0)) / 60
        let seconds = Int(max(timeRemaining, 0)) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    var timeElapsed: TimeInterval { targetDuration - timeRemaining }
}
