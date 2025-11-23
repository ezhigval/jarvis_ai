import SwiftUI

public enum JarvisButtonStyleKind {
    case primary
    case secondary
    case subtle
}

public struct JarvisButton: View {
    private let title: String
    private let systemImage: String?
    private let style: JarvisButtonStyleKind
    private let isLoading: Bool
    private let action: () -> Void

    @Environment(\.colorScheme) private var colorScheme

    public init(_ title: String,
                systemImage: String? = nil,
                style: JarvisButtonStyleKind = .primary,
                isLoading: Bool = false,
                action: @escaping () -> Void) {
        self.title = title
        self.systemImage = systemImage
        self.style = style
        self.isLoading = isLoading
        self.action = action
    }

    public var body: some View {
        Button(action: {
            guard !isLoading else { return }
            JarvisHaptics.shared.softTap()
            action()
        }) {
            HStack(spacing: JarvisSpacing.s) {
                if let image = systemImage {
                    Image(systemName: image)
                }
                Text(title)
                    .font(JarvisTypography.body.weight(.medium))
                if isLoading {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .scaleEffect(0.8)
                }
            }
            .padding(.horizontal, JarvisSpacing.l)
            .padding(.vertical, JarvisSpacing.s)
            .frame(minHeight: 32)
            .frame(maxWidth: .infinity)
            .background(background)
            .foregroundColor(foreground)
            .overlay(border)
            .cornerRadius(JarvisRadius.m)
        }
        .buttonStyle(.plain)
    }

    private var background: some View {
        Group {
            switch style {
            case .primary:
                JarvisColors.accentColor(colorScheme)
            case .secondary:
                Color.clear
            case .subtle:
                Color.clear
            }
        }
    }

    private var foreground: Color {
        switch style {
        case .primary:
            Color.white
        case .secondary, .subtle:
            JarvisColors.primary(colorScheme)
        }
    }

    private var border: some View {
        Group {
            switch style {
            case .primary:
                RoundedRectangle(cornerRadius: JarvisRadius.m)
                    .strokeBorder(Color.clear, lineWidth: 0)
            case .secondary:
                RoundedRectangle(cornerRadius: JarvisRadius.m)
                    .strokeBorder(JarvisColors.stroke(colorScheme), lineWidth: 1)
            case .subtle:
                RoundedRectangle(cornerRadius: JarvisRadius.m)
                    .strokeBorder(Color.clear, lineWidth: 0)
            }
        }
    }
}

