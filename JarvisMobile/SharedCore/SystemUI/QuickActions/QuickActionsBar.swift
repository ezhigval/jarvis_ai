import SwiftUI

public struct QuickActionsBar: View {
    @ObservedObject public var engine: QuickActionsEngine

    public init(engine: QuickActionsEngine) {
        self.engine = engine
    }

    public var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(engine.actions) { action in
                    QuickActionButton(title: action.title, systemImage: action.systemImage) {
                        // Логика быстрого действия будет расширена позднее.
                    }
                }
            }
            .padding(.horizontal, 2)
        }
    }
}

