import SwiftUI

struct SessionReportView: View {
    @EnvironmentObject var router: NavigationRouter
    let session: Session
    
    @StateObject private var viewModel = ReportViewModel()
    
    private var overallScore: Double {
        return session.metrics.clarityScore
    }
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 32) {
                
                VStack(spacing: 8) {
                    Text("Session Complete")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.secondary)
                        .textCase(.uppercase)
                    
                    Text(session.title ?? session.type.rawValue)
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    HStack(spacing: 6) {
                        Image(systemName: "clock")
                        Text(session.durationFormatted)
                    }
                    .font(.subheadline)
                    .foregroundColor(.blue)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(20)
                }
                .padding(.top, 24)
                
                ZStack {
                    Circle()
                        .stroke(Color.gray.opacity(0.2), lineWidth: 16)
                        .frame(width: 160, height: 160)
                    
                    Circle()
                        .trim(from: 0.0, to: CGFloat(overallScore / 100.0))
                        .stroke(
                            LinearGradient(gradient: Gradient(colors: [.blue, .green]), startPoint: .topLeading, endPoint: .bottomTrailing),
                            style: StrokeStyle(lineWidth: 16, lineCap: .round)
                        )
                        .frame(width: 160, height: 160)
                        .rotationEffect(.degrees(-90))
                        .animation(.easeOut(duration: 1.5), value: overallScore)
                    
                    VStack(spacing: 4) {
                        Text("\(Int(overallScore))")
                            .font(.system(size: 48, weight: .bold, design: .rounded))
                        Text("Overall Score")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.vertical, 10)
                
                VStack(alignment: .leading, spacing: 16) {
                    Text("Performance Breakdown")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                        MetricCardView(
                            title: "Pace",
                            value: String(format: "%.0f WPM", session.metrics.paceWPM),
                            icon: "waveform.path.ecg",
                            color: .purple
                        )
                        MetricCardView(
                            title: "Clarity",
                            value: String(format: "%.0f%%", session.metrics.clarityScore),
                            icon: "waveform",
                            color: .blue
                        )
                        MetricCardView(
                            title: "Fillers",
                            value: "\(session.metrics.fillerWordsCount)",
                            icon: "exclamationmark.bubble",
                            color: .orange
                        )
                        MetricCardView(
                            title: "Voice Stability",
                            value: String(format: "%.1f", session.metrics.voiceStability),
                            icon: "mic.fill",
                            color: .green
                        )
                    }
                    .padding(.horizontal)
                }
                
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Image(systemName: "text.bubble.fill")
                            .foregroundColor(.green)
                        Text("Mentor Feedback")
                            .font(.headline)
                    }
                    
                    Text(viewModel.generateFeedback(for: session.metrics))
                        .font(.body)
                        .foregroundColor(.primary.opacity(0.9))
                        .lineSpacing(4)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(UIColor.secondarySystemGroupedBackground))
                .cornerRadius(16)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.green.opacity(0.3), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.03), radius: 8, x: 0, y: 4)
                .padding(.horizontal)
                
                Spacer(minLength: 20)
                
                Button(action: {
                    router.popToRoot()
                }) {
                    Text("Done")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(Color.blue)
                        .cornerRadius(16)
                        .shadow(color: Color.blue.opacity(0.3), radius: 8, x: 0, y: 4)
                }
                .padding(.horizontal)
                .padding(.bottom, 20)
            }
        }
        .background(Color(UIColor.systemGroupedBackground).ignoresSafeArea())
        .navigationTitle("Report")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true) 
    }
}

struct MetricCardView: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(value)
                    .font(.title3)
                    .fontWeight(.bold)
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(UIColor.secondarySystemGroupedBackground))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 3)
    }
}
