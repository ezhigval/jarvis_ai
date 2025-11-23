import SwiftUI

public struct JarvisWaveformV3: View {
    public var amplitude: Double

    @State private var phase: CGFloat = 0

    private let barCount = 7

    public init(amplitude: Double) {
        self.amplitude = amplitude
    }

    public var body: some View {
        GeometryReader { geo in
            HStack(spacing: geo.size.width / CGFloat(barCount * 3)) {
                ForEach(0..<barCount, id: \.self) { index in
                    let progress = CGFloat(index) / CGFloat(barCount - 1)
                    let baseHeight = geo.size.height * 0.25
                    let dynamic = CGFloat(amplitude) * geo.size.height * 0.6
                    let sine = sin(phase + progress * .pi * 1.5)
                    let height = max(4, baseHeight + dynamic * abs(sine))

                    Capsule()
                        .fill(LinearGradient(colors: [
                            Color.accentColor.opacity(0.6),
                            Color.accentColor.opacity(0.2)
                        ], startPoint: .bottom, endPoint: .top))
                        .frame(width: 5, height: height)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        }
        .frame(height: 32)
        .onAppear {
            withAnimation(.linear(duration: 1.2).repeatForever(autoreverses: false)) {
                phase = .pi * 2
            }
        }
    }
}

