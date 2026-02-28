import SwiftUI

@main
struct MyApp: App {
    @StateObject private var router = NavigationRouter()
    
    var body: some Scene {
        WindowGroup {
            NavigationStack(path: $router.path) {
                DashboardView()
                    .navigationDestination(for: AppScreen.self) { screen in
                        switch screen {
                        case .setup:
                            PreparationSetupView()
                        case .duration(let type, let title):
                            DurationSelectionView(type: type, title: title)
                        case .feedbackConfig(let type, let title, let duration):
                            FeedbackConfigView(type: type, title: title, duration: duration)
                        case .alignment(let type, let title, let duration):
                            CameraAlignmentView(type: type, title: title, duration: duration)
                        case .session(let type, let title, let duration):
                            PresentationSessionView(type: type, title: title, duration: duration)
                        case .report(let session):
                            SessionReportView(session: session)
                        }
                    }
            }
            .environmentObject(router)
            
        }
    }
}
