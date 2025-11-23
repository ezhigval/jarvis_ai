import Foundation
import SwiftUI

public struct OnboardingStep: Identifiable {
    public let id = UUID()
    public let title: String
    public let subtitle: String
    public let systemImage: String
}

public struct OnboardingState {
    public var currentIndex: Int
    public var isCompleted: Bool
}

@MainActor
public final class OnboardingManager: ObservableObject {
    @Published public private(set) var state: OnboardingState
    public let steps: [OnboardingStep]

    private let storageKey = "jarvis.onboardingCompleted"

    public init() {
        let completed = UserDefaults.standard.bool(forKey: storageKey)
        self.state = OnboardingState(currentIndex: 0, isCompleted: completed)

        self.steps = [
            OnboardingStep(
                title: "Привет! Я Jarvis",
                subtitle: "Твой персональный ассистент, который живет на твоих устройствах и помогает в работе.",
                systemImage: "sparkles"
            ),
            OnboardingStep(
                title: "Как меня вызвать",
                subtitle: "Тройной тап, жест снизу или иконка в Dynamic Island — и оверлей Jarvis появится поверх любого приложения.",
                systemImage: "wave.3.forward.circle"
            ),
            OnboardingStep(
                title: "Голосовой ввод",
                subtitle: "Нажми на микрофон и говори естественным языком. Jarvis поймёт и выполнит задачу.",
                systemImage: "mic.fill"
            ),
            OnboardingStep(
                title: "Оверлей поверх всего",
                subtitle: "Jarvis появляется поверх любых приложений, не прерывая твою работу.",
                systemImage: "rectangle.inset.filled.and.person.filled"
            ),
            OnboardingStep(
                title: "Синхронизация устройств",
                subtitle: "Все сессии и контекст синхронизируются между iPhone, iPad, Mac и Watch через iCloud.",
                systemImage: "icloud"
            ),
            OnboardingStep(
                title: "Ты готов!",
                subtitle: "Теперь Jarvis всегда рядом. Попробуй спросить его о чём-нибудь прямо сейчас.",
                systemImage: "checkmark.seal"
            )
        ]
    }

    public func markCompleted() {
        state.isCompleted = true
        UserDefaults.standard.set(true, forKey: storageKey)
    }

    public func advance() {
        if state.currentIndex + 1 < steps.count {
            state.currentIndex += 1
        } else {
            markCompleted()
        }
    }
}

