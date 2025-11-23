import SwiftUI
import JarvisCore

struct SettingsView: View {
    @ObservedObject var viewModel: SettingsViewModel

    var body: some View {
        Form {
            Section("Режим работы") {
                Picker("Режим", selection: $viewModel.mode) {
                    Text("Советник").tag(JarvisMode.advisor)
                    Text("Помощник").tag(JarvisMode.assistant)
                    Text("Полный доступ").tag(JarvisMode.fullAccess)
                }
                .pickerStyle(.segmented)
            }

            Section("Функции") {
                Toggle("Анализ экрана (OCR + UI)", isOn: $viewModel.enableScreenAnalysis)
                Toggle("Режим разработчика", isOn: $viewModel.enableDeveloperMode)
                Toggle("Синхронизация через iCloud", isOn: $viewModel.enableCloudSync)
            }

            Section {
                Button("Сохранить") {
                    viewModel.apply()
                }
            }
        }
        .padding()
        .frame(width: 420)
    }
}


