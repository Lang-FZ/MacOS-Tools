import SwiftUI

struct RootTabView: View {
    @EnvironmentObject private var appManager: AppManager

    var body: some View {
        TabView(selection: $appManager.selectedTab) {
            ToolsView()
                .tabItem {
                    Label(appManager.localized("TabBar.Tools"), systemImage: "wrench.and.screwdriver")
                        .accessibilityIdentifier("tab.tools")
                }
                .tag(AppTab.tools)

            SettingsView()
                .tabItem {
                    Label(appManager.localized("TabBar.Settings"), systemImage: "gearshape")
                        .accessibilityIdentifier("tab.settings")
                }
                .tag(AppTab.settings)
        }
        .id(appManager.language)
    }
}
