import SwiftUI
import JarvisCore

public struct CommandModeView: View {
    @ObservedObject private var controller: CommandModeController
    @StateObject private var searchViewModel: SearchBarViewModelV3

    public init(controller: CommandModeController) {
        self.controller = controller
        _searchViewModel = StateObject(wrappedValue: SearchBarViewModelV3(config: nil))
    }

    public var body: some View {
        VStack(spacing: 10) {
            SearchBarV3(viewModel: searchViewModel)

            if controller.statusText.isEmpty == false {
                Text(controller.statusText)
                    .font(.footnote)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding()
        .onAppear {
            searchViewModel.onSubmit = { text in
                controller.execute(text: text)
            }
        }
    }
}

