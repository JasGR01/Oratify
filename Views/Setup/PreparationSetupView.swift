import SwiftUI

struct PreparationSetupView: View {
    @EnvironmentObject var router: NavigationRouter
    @StateObject private var viewModel = SetupViewModel()
    var body: some View {
        Form {
            Section(header: Text("Presentation Type")) {
                Picker("Type", selection: $viewModel.selectedType) {
                    ForEach(PresentationType.allCases) { type in
                        Text(type.rawValue).tag(type)
                    }
                }
                .pickerStyle(.menu)
            }

            Section(header: Text("Title (Optional)")) {
                TextField("E.g., Final Thesis Defense", text: $viewModel.title)
            }
        }
        .navigationTitle("Setup")
        .safeAreaInset(edge: .bottom) {
            Button(action: {
                router.navigate(to: .duration(viewModel.selectedType, viewModel.title))
            }) {
                Text("Continue")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(12)
            }
            .padding()
        }
    }
}
