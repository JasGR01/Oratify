import Foundation

enum GuidanceIntensity: String {
    case minimal
    case balanced
    case active

    var allowedPriorities: Set<EventPriority> {
        switch self {
        case .minimal:  return [.high]
        case .balanced: return [.high, .medium]
        case .active:   return [.high, .medium, .low]
        }
    }

    var globalCooldown: TimeInterval {
        switch self {
        case .minimal:  return 7.0
        case .balanced: return 5.0
        case .active:   return 3.0
        }
    }

    var displayName: String {
        switch self {
        case .minimal:  return "Minimal"
        case .balanced: return "Balanced"
        case .active:   return "Active"
        }
    }

    var description: String {
        switch self {
        case .minimal:  return "High-priority alerts only, with longer gaps"
        case .balanced: return "Medium and high-priority, normal sensitivity"
        case .active:   return "All feedback, faster and more responsive"
        }
    }
}

enum EventPriority {
    case high, medium, low
}
