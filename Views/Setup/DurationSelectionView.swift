import SwiftUI

struct DurationSelectionView: View {
    @EnvironmentObject var router: NavigationRouter
    let type: PresentationType
    let title: String?

    @StateObject private var viewModel = SetupViewModel()
    var body: some View {
        VStack(spacing: 20) {
            Text("Select Duration")
                .font(.title2)
                .fontWeight(.bold)

            ForEach(viewModel.defaultDurations, id: \.self) { duration in
                Button(action: {
                    startSession(duration: duration)
                }) {
                    Text("\(Int(duration / 60)) Minutes")
                        .font(.headline)
                        .foregroundColor(.primary)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(UIColor.secondarySystemBackground))
                        .cornerRadius(12)
                }
            }

            Divider()
                .padding(.vertical)

            HStack {
                Text("Custom (min):")
                TextField("E.g., 15", text: $viewModel.customDurationText)
                    .keyboardType(.numberPad)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .frame(width: 80)
            }

            Spacer()

            Button(action: {
                if let customMin = Double(viewModel.customDurationText), customMin > 0 {
                    startSession(duration: customMin * 60)
                }
            }) {
                Text("Start Custom Session")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(viewModel.customDurationText.isEmpty ? Color.gray : Color.blue)
                    .cornerRadius(12)
            }
            .disabled(viewModel.customDurationText.isEmpty)
        }
        .padding()
        .navigationTitle("Duration")
    }

    private func startSession(duration: TimeInterval) {
        router.navigate(to: .feedbackConfig(type, title, duration))
    }
}
