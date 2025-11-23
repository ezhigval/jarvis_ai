import SwiftUI
import JarvisCore

public struct SearchBarV3: View {
    @ObservedObject private var viewModel: SearchBarViewModelV3

    public init(viewModel: SearchBarViewModelV3) {
        self.viewModel = viewModel
    }

    public var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)

                TextField("Поиск или команда", text: $viewModel.text, onCommit: {
                    viewModel.commit()
                })
                .textFieldStyle(.plain)

                if viewModel.text.isEmpty == false {
                    Button {
                        viewModel.text = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))

            if viewModel.suggestions.isEmpty == false {
                suggestionsList
            }
        }
    }

    private var suggestionsList: some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach(viewModel.suggestions) { suggestion in
                Button {
                    viewModel.applySuggestion(suggestion)
                    viewModel.commit()
                } label: {
                    HStack {
                        Text(suggestion.title)
                            .foregroundColor(.primary)
                        Spacer()
                        if let subtitle = suggestion.subtitle {
                            Text(subtitle)
                                .font(.footnote)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(8)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

