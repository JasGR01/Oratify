import SwiftUI

struct FeedbackConfigView: View {
    @EnvironmentObject var router: NavigationRouter
    let type: PresentationType
    let title: String?
    let duration: TimeInterval

    @AppStorage("feedbackStrategy")   private var strategyRaw:  String = FeedbackStrategy.live.rawValue
    @AppStorage("deliveryMode")       private var deliveryRaw:  String = DeliveryMode.voice.rawValue
    @AppStorage("guidanceIntensity")  private var intensityRaw: String = GuidanceIntensity.balanced.rawValue

    @State private var step: Int = 0
    @State private var stepOffset: CGFloat = 0

    private var strategy:  FeedbackStrategy  { FeedbackStrategy(rawValue: strategyRaw)   ?? .live }
    private var delivery:  DeliveryMode      { DeliveryMode(rawValue: deliveryRaw)        ?? .voice }
    private var intensity: GuidanceIntensity { GuidanceIntensity(rawValue: intensityRaw)  ?? .balanced }

    var body: some View {
        ZStack {
            Color(white: 0.07).edgesIgnoringSafeArea(.all)

            VStack(spacing: 0) {
                // Step progress dots
                HStack(spacing: 8) {
                    ForEach(0..<totalSteps, id: \.self) { i in
                        Circle()
                            .fill(i <= step ? Color.white : Color.white.opacity(0.25))
                            .frame(width: 6, height: 6)
                            .animation(.easeInOut(duration: 0.3), value: step)
                    }
                }
                .padding(.top, 20)
                .padding(.bottom, 32)

                // Card content
                ZStack {
                    strategyCard
                        .opacity(step == 0 ? 1 : 0)
                        .offset(x: step == 0 ? 0 : -40)
                        .animation(.easeInOut(duration: 0.3), value: step)

                    deliveryCard
                        .opacity(step == 1 ? 1 : 0)
                        .offset(x: step == 1 ? 0 : (step < 1 ? 40 : -40))
                        .animation(.easeInOut(duration: 0.3), value: step)

                    intensityCard
                        .opacity(step == 2 ? 1 : 0)
                        .offset(x: step == 2 ? 0 : 40)
                        .animation(.easeInOut(duration: 0.3), value: step)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                // Navigation button
                Button(action: advance) {
                    Text(ctaLabel)
                        .font(.headline)
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(Color.white)
                        .cornerRadius(16)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
        .navigationBarHidden(true)
    }


    private var strategyCard: some View {
        VStack(spacing: 28) {
            cardHeader(
                icon: "brain.head.profile",
                title: "How would you like guidance?",
                subtitle: "Choose your practice mode"
            )

            VStack(spacing: 14) {
                strategyOption(
                    .live,
                    icon: "waveform.badge.mic",
                    label: "Live Suggestions",
                    detail: "Real-time coaching as you speak"
                )
                strategyOption(
                    .reportOnly,
                    icon: "doc.text.magnifyingglass",
                    label: "Report Only",
                    detail: "Analyze silently, review after"
                )
            }
            .padding(.horizontal, 24)
        }
    }


    private var deliveryCard: some View {
        VStack(spacing: 28) {
            cardHeader(
                icon: "antenna.radiowaves.left.and.right",
                title: "How should feedback arrive?",
                subtitle: "Pick your preferred delivery"
            )

            VStack(spacing: 14) {
                deliveryOption(
                    .voice,
                    icon: "waveform",
                    label: "Voice Mentor",
                    detail: "Calm spoken prompts"
                )
                deliveryOption(
                    .text,
                    icon: "text.bubble",
                    label: "On-Screen Text",
                    detail: "Subtle floating cues"
                )
                deliveryOption(
                    .hybrid,
                    icon: "slider.horizontal.3",
                    label: "Hybrid",
                    detail: "Voice for urgent, text for minor"
                )
            }
            .padding(.horizontal, 24)
        }
    }


    private var intensityCard: some View {
        VStack(spacing: 28) {
            cardHeader(
                icon: "gauge.medium",
                title: "How much guidance?",
                subtitle: "Set your coaching level"
            )

            VStack(spacing: 14) {
                intensityOption(.minimal,  icon: "moon",          accentColor: Color(hue: 0.58, saturation: 0.5, brightness: 0.85))
                intensityOption(.balanced, icon: "leaf",          accentColor: Color(hue: 0.35, saturation: 0.55, brightness: 0.75))
                intensityOption(.active,   icon: "bolt.fill",     accentColor: Color(hue: 0.12, saturation: 0.65, brightness: 0.95))
            }
            .padding(.horizontal, 24)
        }
    }


    private func cardHeader(icon: String, title: String, subtitle: String) -> some View {
        VStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 34, weight: .light))
                .foregroundColor(.white.opacity(0.85))
            Text(title)
                .font(.title3).fontWeight(.semibold)
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
            Text(subtitle)
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.45))
        }
        .padding(.horizontal, 24)
    }

    private func strategyOption(_ value: FeedbackStrategy, icon: String, label: String, detail: String) -> some View {
        let selected = strategy == value
        return Button(action: { strategyRaw = value.rawValue }) {
            optionRow(icon: icon, label: label, detail: detail, selected: selected)
        }
    }

    private func deliveryOption(_ value: DeliveryMode, icon: String, label: String, detail: String) -> some View {
        let selected = delivery == value
        return Button(action: { deliveryRaw = value.rawValue }) {
            optionRow(icon: icon, label: label, detail: detail, selected: selected)
        }
    }

    private func intensityOption(_ value: GuidanceIntensity, icon: String, accentColor: Color) -> some View {
        let selected = intensity == value
        return Button(action: { intensityRaw = value.rawValue }) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(selected ? accentColor : .white.opacity(0.5))
                    .frame(width: 28)

                VStack(alignment: .leading, spacing: 2) {
                    Text(value.displayName)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(selected ? .white : .white.opacity(0.7))
                    Text(value.description)
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.4))
                }

                Spacer()

                if selected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(accentColor)
                        .font(.system(size: 18))
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(selected ? Color(white: 0.15) : Color(white: 0.11))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(selected ? accentColor.opacity(0.6) : Color.clear, lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }

    private func optionRow(icon: String, label: String, detail: String, selected: Bool) -> some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(selected ? .white : .white.opacity(0.45))
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(selected ? .white : .white.opacity(0.7))
                Text(detail)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.4))
            }

            Spacer()

            if selected {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.white)
                    .font(.system(size: 18))
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(selected ? Color(white: 0.18) : Color(white: 0.11))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(selected ? Color.white.opacity(0.35) : Color.clear, lineWidth: 1)
                )
        )
        .buttonStyle(.plain)
    }


    private var totalSteps: Int {
        strategy == .reportOnly ? 1 : 3
    }

    private var ctaLabel: String {
        if strategy == .reportOnly { return "Start Session" }
        return step < 2 ? "Continue" : "Start Session"
    }

    private func advance() {
        if strategy == .reportOnly {
            navigateToAlignment()
            return
        }
        if step < 2 {
            withAnimation { step += 1 }
        } else {
            navigateToAlignment()
        }
    }

    private func navigateToAlignment() {
        router.navigate(to: .alignment(type, title, duration))
    }
}
