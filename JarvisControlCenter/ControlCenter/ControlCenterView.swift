import SwiftUI
import JarvisCore

struct ControlCenterView: View {
    @EnvironmentObject private var context: ControlCenterContext

    var body: some View {
        TabView {
            DashboardTabView()
                .tabItem {
                    Label("Dashboard", systemImage: "speedometer")
                }

            ConfigTabView()
                .tabItem {
                    Label("Config", systemImage: "slider.horizontal.3")
                }

            SkillsTabView()
                .tabItem {
                    Label("Skills", systemImage: "wand.and.stars")
                }

            DevicesTabView()
                .tabItem {
                    Label("Devices", systemImage: "desktopcomputer")
                }

            MemoryTabView()
                .tabItem {
                    Label("Memory", systemImage: "brain.head.profile")
                }

            DevConsoleTabView()
                .tabItem {
                    Label("Developer", systemImage: "terminal")
                }
        }
        .frame(minWidth: 900, minHeight: 600)
    }
}

// MARK: - Dashboard

struct DashboardTabView: View {
    @EnvironmentObject private var context: ControlCenterContext
    @State private var deviceCount: Int = 0
    @State private var lastUpdated: Date = .now

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Jarvis Control Center")
                .font(.largeTitle)

            Text("Config version: \(context.dynamicConfig?.current.version ?? 0)")
            Text("Devices known: \(deviceCount + 1)") // including local
            Text("Last refresh: \(lastUpdated.formatted(date: .omitted, time: .standard))")

            Spacer()
        }
        .padding()
        .task {
            await refresh()
        }
    }

    private func refresh() async {
        while !Task.isCancelled {
            let remote = context.deviceBridge?.getCachedStates() ?? []
            await MainActor.run {
                self.deviceCount = remote.count
                self.lastUpdated = Date()
            }
            try? await Task.sleep(nanoseconds: 5_000_000_000)
        }
    }
}

// MARK: - Config

struct ConfigTabView: View {
    @EnvironmentObject private var context: ControlCenterContext
    @State private var maxSteps: Int = 0
    @State private var retryLimit: Int = 0
    @State private var allowParallel: Bool = true
    @State private var statusMessage: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let bundle = context.dynamicConfig?.current {
                Text("Version: \(bundle.version)")
                Text("Updated: \(bundle.updatedAt.formatted())")

                Divider()

                Text("Agent settings").font(.headline)
                Stepper("Max steps: \(maxSteps)", value: $maxSteps, in: 1...100)
                Stepper("Retry limit: \(retryLimit)", value: $retryLimit, in: 0...10)
                Toggle("Allow parallel", isOn: $allowParallel)

                Button("Push Config Update") {
                    Task {
                        await pushUpdate()
                    }
                }
                .padding(.top, 8)

                if statusMessage.isEmpty == false {
                    Text(statusMessage)
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
            } else {
                Text("Dynamic config is disabled.")
            }

            Spacer()
        }
        .padding()
        .onAppear {
            if let bundle = context.dynamicConfig?.current {
                maxSteps = bundle.agent.maxSteps
                retryLimit = bundle.agent.retryLimit
                allowParallel = bundle.agent.allowParallel
            }
        }
    }

    private func pushUpdate() async {
        guard var bundle = context.dynamicConfig?.current else { return }
        bundle.agent = AgentConfig(
            maxSteps: maxSteps,
            retryLimit: retryLimit,
            allowParallel: allowParallel,
            skillInfluence: bundle.agent.skillInfluence
        )

        context.dynamicConfig?.updateCurrent(bundle)
        await context.dynamicConfig?.pushCurrentToCloud()

        await MainActor.run {
            statusMessage = "Pushed config v\(bundle.version) at \(Date().formatted(date: .omitted, time: .standard))"
        }
    }
}

// MARK: - Skills

struct SkillsTabView: View {
    @EnvironmentObject private var context: ControlCenterContext

    var body: some View {
        VStack(alignment: .leading) {
            if let bundle = context.dynamicConfig?.current {
                List {
                    ForEach(bundle.skills, id: \.id) { skill in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(skill.id)
                                    .font(.headline)
                                Text(skill.description)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Toggle("Enabled", isOn: .constant(skill.enabled))
                                .labelsHidden()
                                .disabled(true) // v2 UI: отображаем, но не редактируем без серверной логики
                        }
                    }
                }
            } else {
                Text("Dynamic config is disabled.")
            }
        }
        .padding()
    }
}

// MARK: - Devices

struct DevicesTabView: View {
    @EnvironmentObject private var context: ControlCenterContext
    @State private var devices: [DeviceState] = []

    var body: some View {
        VStack(alignment: .leading) {
            List {
                Section("Local") {
                    DeviceRowView(state: context.localDeviceState)
                }

                Section("Remote devices") {
                    ForEach(devices, id: \.id) { state in
                        DeviceRowView(state: state)
                    }
                }
            }
        }
        .task {
            await refreshLoop()
        }
    }

    private func refreshLoop() async {
        while !Task.isCancelled {
            let states = context.deviceBridge?.getCachedStates() ?? []
            await MainActor.run {
                self.devices = states
            }
            try? await Task.sleep(nanoseconds: 5_000_000_000)
        }
    }
}

struct DeviceRowView: View {
    let state: DeviceState

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(state.device.name)
                    .font(.headline)
                Text("(\(state.device.type.rawValue))")
                    .foregroundColor(.secondary)
                if state.online {
                    Text("online").foregroundColor(.green)
                } else {
                    Text("offline").foregroundColor(.red)
                }
            }
            Text("Capabilities: heavyLLM=\(state.capabilities.heavyLLM), uiActions=\(state.capabilities.uiActions), voice=\(state.capabilities.voiceInput), files=\(state.capabilities.fileOperations), coding=\(state.capabilities.codingTasks)")
                .font(.footnote)
            Text("Last seen: \(state.lastSeen.formatted())")
                .font(.footnote)
        }
    }
}

// MARK: - Memory

struct MemoryTabView: View {
    @EnvironmentObject private var context: ControlCenterContext
    @State private var query: String = ""
    @State private var memories: [MemoryItem] = []

    var body: some View {
        VStack {
            HStack {
                TextField("Search...", text: $query)
                Button("Search") {
                    Task { await reload() }
                }
                Button("Clear all") {
                    Task { await clearAll() }
                }
            }
            .padding()

            List {
                ForEach(memories, id: \.id) { item in
                    VStack(alignment: .leading) {
                        Text(item.content)
                        Text("Type: \(item.type.rawValue), importance=\(item.importance)")
                            .font(.footnote)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .task {
            await reload()
        }
    }

    private func reload() async {
        let text = query.isEmpty ? " " : query
        let items = await context.environment.memoryManager.relevantMemories(for: text)
        await MainActor.run {
            self.memories = items
        }
    }

    private func clearAll() async {
        do {
            try await context.environment.memoryStore.pruneIfNeeded(maxItems: 0)
            await reload()
        } catch {
            // Для v1 просто игнорируем ошибку, детали — в логах ядра.
        }
    }
}

// MARK: - Developer console

final class CCDeveloperConsoleViewModel: ObservableObject {
    @Published var lines: [String] = []
    private var started = false

    func start(stream: AsyncStream<DeveloperEvent>) {
        guard started == false else { return }
        started = true

        Task {
            for await event in stream {
                let text: String?
                switch event {
                case .agentThought(let t):
                    text = "THOUGHT: \(t)"
                case .agentError(let m):
                    text = "AGENT ERROR: \(m)"
                case .distPlanGenerated(let t):
                    text = "DIST PLAN: \(t ?? "")"
                case .distBatchStart(let idx, let steps):
                    text = "DIST BATCH \(idx) START: \(steps)"
                case .configLoaded(let v):
                    text = "CONFIG LOADED v\(v)"
                case .configApplied(let v):
                    text = "CONFIG APPLIED v\(v)"
                case .configRejected(let reason):
                    text = "CONFIG REJECTED: \(reason)"
                case .configRollback(let v):
                    text = "CONFIG ROLLBACK v\(v)"
                default:
                    text = nil
                }

                if let line = text {
                    await MainActor.run {
                        self.lines.append(line)
                    }
                }
            }
        }
    }
}

struct DevConsoleTabView: View {
    @EnvironmentObject private var context: ControlCenterContext
    @StateObject private var viewModel = CCDeveloperConsoleViewModel()

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading) {
                    ForEach(Array(viewModel.lines.enumerated()), id: \.offset) { idx, line in
                        Text(line)
                            .font(.system(.footnote, design: .monospaced))
                            .id(idx)
                    }
                }
                .padding()
            }
            .onChange(of: viewModel.lines.count) { newValue in
                if newValue > 0 {
                    proxy.scrollTo(newValue - 1, anchor: .bottom)
                }
            }
        }
        .task {
            if let stream = context.developerStream {
                viewModel.start(stream: stream)
            }
        }
    }
}


