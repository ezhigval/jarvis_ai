import SwiftUI

public struct JarvisWaveformView: View {
    public var amplitude: Double

    public init(amplitude: Double) {
        self.amplitude = amplitude
    }

    public var body: some View {
        GeometryReader { geo in
            HStack(spacing: 3) {
                ForEach(0..<12, id: \.self) { index in
                    let normalized = max(0.1, min(1.0, amplitude))
                    Capsule()
                        .fill(Color.accentColor.opacity(0.7))
                        .frame(
                            width: (geo.size.width / 20),
                            height: 4 + CGFloat(normalized) * CGFloat(8 + index % 4)
                        )
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        }
        .frame(height: 24)
    }
}

