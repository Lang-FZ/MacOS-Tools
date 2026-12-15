import SwiftUI

@main
struct MacOSToolsApp: App {
    @StateObject private var csvStore = CSVStore()

    var body: some Scene {
        WindowGroup("MacOS Tools") {
            AppManager.shared.rootTabView
                .environmentObject(csvStore)
                .environmentObject(AppManager.shared)
                .frame(minWidth: 980, minHeight: 640)
                .background(WindowAccessor())
        }
        .defaultSize(width: 1120, height: 760)
        .windowResizability(.contentMinSize)
    }
}
