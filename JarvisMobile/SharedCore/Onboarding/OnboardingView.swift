import SwiftUI

public struct OnboardingView: View {
    @ObservedObject private var manager: OnboardingManager
    private let permissions = MobilePermissions()

    public init(manager: OnboardingManager) {
        self.manager = manager
    }

    public var body: some View {
        VStack {
            TabView(selection: Binding(
                get: { manager.state.currentIndex },
                set: { _ in }
            )) {
                ForEach(Array(manager.steps.enumerated()), id: \.offset) { index, step in
                    VStack(spacing: 16) {
                        Image(systemName: step.systemImage)
                            .font(.system(size: 44))
                            .foregroundColor(.accentColor)
                            .padding(.bottom, 8)
                        Text(step.title)
                            .font(.largeTitle.bold())
                            .multilineTextAlignment(.center)
                        Text(step.subtitle)
                            .font(.body)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        Spacer()
                        if step.title == "Разрешения" {
                            Button("Разрешить доступ") {
                                Task {
                                    await permissions.request(.microphone)
                                    await permissions.request(.speech)
                                    await permissions.request(.notifications)
                                }
                            }
                            .buttonStyle(.borderedProminent)
                        }
                    }
                    .tag(index)
                }
            }
            // На macOS .page недоступен, поэтому используем условную компиляцию.
            #if os(iOS) || os(tvOS) || os(watchOS)
            .tabViewStyle(.page)
            #endif

            HStack {
                Spacer()
                Button(manager.state.currentIndex + 1 == manager.steps.count ? "Готово" : "Продолжить") {
                    manager.advance()
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
        }
        .padding(.top, 40)
        .background(.regularMaterial)
    }
}

public struct OnboardingAppWrapper<Content: View>: View {
    @ObservedObject private var manager: OnboardingManager
    private let content: () -> Content

    public init(manager: OnboardingManager, @ViewBuilder content: @escaping () -> Content) {
        self.manager = manager
        self.content = content
    }

    public var body: some View {
        ZStack {
            content()
            if manager.state.isCompleted == false {
                OnboardingView(manager: manager)
                    .ignoresSafeArea()
                    .transition(.opacity)
            }
        }
    }
}

