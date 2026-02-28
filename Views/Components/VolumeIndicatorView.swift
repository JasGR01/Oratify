import SwiftUI

struct VolumeIndicatorView: View {
    let volume: Double

    private var barColor: Color {
        if volume < 0.15 {
            return Color(hue: 0.10, saturation: 0.55, brightness: 0.85).opacity(0.75)
        } else if volume > 0.85 {
            return Color(hue: 0.60, saturation: 0.35, brightness: 0.95).opacity(0.75)
        } else {
            return Color(hue: 0.50, saturation: 0.45, brightness: 0.75).opacity(0.75)
        }
    }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.white.opacity(0.08))
                    .frame(width: geo.size.width, height: geo.size.height)

                Capsule()
                    .fill(barColor)
                    .frame(width: max(4, geo.size.width * volume), height: geo.size.height)
                    .animation(.easeOut(duration: 0.08), value: volume)
            }
        }
        .frame(width: 120, height: 4)
    }
}
