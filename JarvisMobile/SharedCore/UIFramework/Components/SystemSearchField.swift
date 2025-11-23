import SwiftUI

public struct SystemSearchField: View {
    @Binding private var text: String

    public init(text: Binding<String>) {
        self._text = text
    }

    public var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            TextField("Search or ask Jarvis", text: $text)
                .textFieldStyle(.plain)
        }
        .padding(10)
        .background(.thinMaterial)
        .cornerRadius(16)
    }
}

