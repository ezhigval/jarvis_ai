import SwiftUI

public struct JarvisListRow: View {
    private let systemImage: String
    private let title: String
    private let subtitle: String?
    private let showChevron: Bool

    @Environment(\.colorScheme) private var colorScheme

    public init(systemImage: String,
                title: String,
                subtitle: String? = nil,
                showChevron: Bool = true) {
        self.systemImage = systemImage
        self.title = title
        self.subtitle = subtitle
        self.showChevron = showChevron
    }

    public var body: some View {
        HStack(spacing: JarvisSpacing.m) {
            Image(systemName: systemImage)
                .font(.system(size: 18))
                .frame(width: 28, height: 28)
                .foregroundColor(JarvisColors.accentColor(colorScheme))
                .background(
                    Circle()
                        .fill(JarvisColors.accentColor(colorScheme).opacity(0.12))
                )

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(JarvisTypography.body.weight(.medium))
                if let subtitle {
                    Text(subtitle)
                        .font(JarvisTypography.caption)
                        .foregroundColor(JarvisColors.secondaryLabel(colorScheme))
                }
            }

            Spacer()

            if showChevron {
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(JarvisColors.secondaryLabel(colorScheme))
            }
        }
        .padding(.vertical, JarvisSpacing.s)
        .padding(.horizontal, JarvisSpacing.m)
        .background(Color.clear)
    }
}

