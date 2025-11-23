import SwiftUI

public final class JarvisSearchBarViewModel: ObservableObject {
    @Published public var text: String = ""
    public var onSubmit: ((String) -> Void)?

    public init() {}

    public func commit() {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.isEmpty == false else { return }
        onSubmit?(trimmed)
    }
}

public struct JarvisSearchBar: View {
    @ObservedObject private var viewModel: JarvisSearchBarViewModel
    public var showsMic: Bool
    public var onMicTap: (() -> Void)?

    @FocusState private var isFocused: Bool
    @Environment(\.colorScheme) private var colorScheme

    public init(viewModel: JarvisSearchBarViewModel,
                showsMic: Bool = true,
                onMicTap: (() -> Void)? = nil) {
        self.viewModel = viewModel
        self.showsMic = showsMic
        self.onMicTap = onMicTap
    }

    public var body: some View {
        HStack(spacing: JarvisSpacing.s) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(JarvisColors.secondaryLabel(colorScheme))

            TextField("Поиск или команда", text: $viewModel.text)
                .textFieldStyle(.plain)
                .font(JarvisTypography.body)
                .focused($isFocused)
                .onSubmit {
                    viewModel.commit()
                }

            if viewModel.text.isEmpty == false {
                Button {
                    withAnimation(JarvisMotion.fadeOut) {
                        viewModel.text = ""
                    }
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(JarvisColors.secondaryLabel(colorScheme))
                }
                .buttonStyle(.plain)
            }

            if showsMic {
                Button {
                    JarvisHaptics.shared.softTap()
                    onMicTap?()
                } label: {
                    Image(systemName: "mic.fill")
                        .font(.system(size: 16, weight: .medium))
                        .padding(6)
                        .background(Circle().fill(.thinMaterial))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, JarvisSpacing.m)
        .padding(.vertical, JarvisSpacing.s)
        .background(
            RoundedRectangle(cornerRadius: JarvisRadius.l, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: JarvisRadius.l, style: .continuous)
                        .stroke(isFocused ? JarvisColors.accentColor(colorScheme).opacity(0.8) : JarvisColors.stroke(colorScheme), lineWidth: isFocused ? 1.2 : 0.8)
                )
        )
        .shadow(color: Color.black.opacity(isFocused ? 0.25 : 0.12), radius: isFocused ? 14 : 8, x: 0, y: 4)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                withAnimation(JarvisMotion.springMedium) {
                    isFocused = true
                }
            }
        }
    }
}

