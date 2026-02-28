import SwiftUI

@MainActor
class SetupViewModel: ObservableObject {
    @Published var selectedType: PresentationType = .academic
    @Published var title: String = ""
    @Published var customDurationText: String = ""
    
    let defaultDurations: [TimeInterval] = [120, 300, 600] 
}
