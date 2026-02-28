import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var router: NavigationRouter
    @StateObject private var viewModel = DashboardViewModel()
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Ready to Practice?")
                    .font(.title)
                    .fontWeight(.bold)
                
                if let lastSession = viewModel.lastSession {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Last Session")
                            .font(.headline)
                        Text(lastSession.title ?? lastSession.type.rawValue)
                        Text("Duration: \(lastSession.durationFormatted)")
                            .foregroundColor(.secondary)
                            
                        if let trend = viewModel.trendMessage {
                            Text(trend)
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundColor(.green)
                                .padding(.top, 4)
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(UIColor.secondarySystemBackground))
                    .cornerRadius(12)
                }
                
                VStack(alignment: .leading) {
                    Text("Daily Tip")
                        .font(.headline)
                        .foregroundColor(.blue)
                    Text(viewModel.dailyTip)
                        .font(.subheadline)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.blue.opacity(0.1))
                .cornerRadius(12)
                
                Spacer(minLength: 40)
                
                Button(action: {
                    router.navigate(to: .setup)
                }) {
                    Text("Start Preparation")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(12)
                }
            }
            .padding()
        }
        .navigationTitle("Dashboard")
        .onAppear {
            viewModel.loadData()
        }
    }
}
