import SwiftUI

struct TextSuggestionView: View {
    let message: String?

    @State private var isVisible = false

    var body: some View {
        Group {
            if let text = message {
                Text(text)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(Color.white.opacity(0.90))
                    .padding(.horizontal, 18)
                    .padding(.vertical, 9)
                    .background(
                        Capsule()
                            .fill(Color(white: 0.14, opacity: 0.78))
                            .background(
                                Capsule()
                                    .fill(.ultraThinMaterial)
                            )
                    )
                    .opacity(isVisible ? 1 : 0)
                    .scaleEffect(isVisible ? 1 : 0.92)
                    .onAppear {
                        withAnimation(.easeOut(duration: 0.25)) {
                            isVisible = true
                        }
                    }
                    .onChange(of: text) { _ in
                        isVisible = false
                        withAnimation(.easeOut(duration: 0.25)) {
                            isVisible = true
                        }
                    }
            }
        }
        .onChange(of: message) { newValue in
            if newValue == nil {
                withAnimation(.easeIn(duration: 0.4)) {
                    isVisible = false
                }
            }
        }
        .animation(.easeIn(duration: 0.4), value: message == nil)
    }
}
