import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var appManager: AppManager

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker(
                        appManager.localized("Settings.Language.Title"),
                        selection: $appManager.language
                    ) {
                        ForEach(AppLanguage.allCases) { language in
                            Text(language.nativeName)
                                .tag(language)
                        }
                    }
                    .pickerStyle(.segmented)
                    .accessibilityIdentifier("settings.languagePicker")
                } header: {
                    Text(appManager.localized("Settings.Language.Section"))
                } footer: {
                    Text(appManager.localized("Settings.Language.Footer"))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .formStyle(.grouped)
            .accessibilityIdentifier("settings.page")
            .navigationTitle(appManager.localized("TabBar.Settings"))
        }
    }
}
