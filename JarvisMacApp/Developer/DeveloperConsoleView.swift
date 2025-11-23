import SwiftUI
import JarvisCore

struct DeveloperConsoleView: View {
    @StateObject private var viewModel = DeveloperConsoleViewModel()
    private let stream: AsyncStream<DeveloperEvent>

    init(stream: AsyncStream<DeveloperEvent>) {
        self.stream = stream
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Developer Console")
                .font(.headline)

            HStack {
                LogsView(logs: viewModel.logs)
                PromptView(prompts: viewModel.prompts)
                AgentView(steps: viewModel.agentSteps)
            }
            .frame(maxHeight: .infinity)
        }
        .padding(8)
        .background(Color(NSColor.windowBackgroundColor))
        .onAppear {
            viewModel.startListening(stream)
        }
    }
}

private struct LogsView: View {
    let logs: [String]

    var body: some View {
        VStack(alignment: .leading) {
            Text("Logs").font(.subheadline).bold()
            ScrollView {
                ForEach(Array(logs.enumerated()), id: \.offset) { _, line in
                    Text(line)
                        .font(.caption)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .frame(minWidth: 200)
    }
}

private struct PromptView: View {
    let prompts: [String]

    var body: some View {
        VStack(alignment: .leading) {
            Text("Prompts").font(.subheadline).bold()
            ScrollView {
                ForEach(Array(prompts.enumerated()), id: \.offset) { _, text in
                    Text(text)
                        .font(.caption2)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.bottom, 4)
                }
            }
        }
        .frame(minWidth: 200)
    }
}

private struct AgentView: View {
    let steps: [String]

    var body: some View {
        VStack(alignment: .leading) {
            Text("Agent").font(.subheadline).bold()
            ScrollView {
                ForEach(Array(steps.enumerated()), id: \.offset) { _, text in
                    Text(text)
                        .font(.caption2)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.bottom, 2)
                }
            }
        }
        .frame(minWidth: 200)
    }
}



