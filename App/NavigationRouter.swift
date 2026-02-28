import SwiftUI

enum AppScreen: Hashable {
    case setup
    case duration(PresentationType, String?)
    case feedbackConfig(PresentationType, String?, TimeInterval)
    case alignment(PresentationType, String?, TimeInterval)
    case session(PresentationType, String?, TimeInterval)
    case report(Session)
}

@MainActor
class NavigationRouter: ObservableObject {
    @Published var path = NavigationPath()
    
    func navigate(to screen: AppScreen) {
        path.append(screen)
    }
    
    func popToRoot() {
        path.removeLast(path.count)
    }
    
    func pop() {
        if !path.isEmpty {
            path.removeLast()
        }
    }
}
