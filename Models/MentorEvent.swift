import Foundation

enum MentorEvent: String, CaseIterable, Equatable {
    case eyeContact
    case headPosition
    case volumeTooHigh
    case lowVolume
    case paceTooFast
    case paceTooSlow
    case extendedSilence
    case highFillerUsage
    case monotoneDelivery
    case handMovement
    case steadyImprovement

    var priority: EventPriority {
        switch self {
        case .eyeContact, .headPosition, .volumeTooHigh, .lowVolume,
             .paceTooFast, .highFillerUsage:
            return .high
        case .paceTooSlow, .extendedSilence, .monotoneDelivery:
            return .medium
        case .handMovement, .steadyImprovement:
            return .low
        }
    }

    var prompts: [String] {
        switch self {
        case .eyeContact:
            return [
                "Eyes forward",
                "Look up gently",
                "Stay with them",
                "Eyes on camera"
            ]
        case .headPosition:
            return [
                "Lift your chin",
                "Stay centered",
                "Head up slightly",
                "Eyes level"
            ]
        case .volumeTooHigh:
            return [
                "Soften slightly",
                "Ease it down",
                "A touch softer",
                "Let it breathe"
            ]
        case .lowVolume:
            return [
                "A little louder",
                "Project gently",
                "Share your voice",
                "Give it voice"
            ]
        case .paceTooFast:
            return [
                "Slow slightly",
                "Steady pace",
                "Let it land",
                "Give it room"
            ]
        case .paceTooSlow:
            return [
                "Keep the flow",
                "Gentle momentum",
                "Keep it moving",
                "Stay with it"
            ]
        case .extendedSilence:
            return [
                "Keep flowing",
                "Continue speaking",
                "Find your thread",
                "Pick it up"
            ]
        case .highFillerUsage:
            return [
                "Take your time",
                "Let it settle",
                "Breathe and continue",
                "Pause is fine"
            ]
        case .monotoneDelivery:
            return [
                "Add some warmth",
                "Vary your tone",
                "Bring expression",
                "Let it colour"
            ]
        case .handMovement:
            return [
                "Calm hands",
                "Ease movement",
                "Let hands settle",
                "Still and steady"
            ]
        case .steadyImprovement:
            return [
                "You're doing well",
                "Clear and steady",
                "Great rhythm",
                "Keep this up"
            ]
        }
    }
}
