import AppKit
import Combine
import Foundation
import SwiftUI

enum AppLanguage: String, CaseIterable, Identifiable, Sendable {
    case chinese = "zh-Hans"
    case english = "en"

    var id: String { rawValue }

    var nativeName: String {
        switch self {
        case .chinese:
            return "中文"
        case .english:
            return "English"
        }
    }
}

enum AppTab: Hashable {
    case tools
    case settings
}

extension Notification.Name {
    static let macOSToolsLanguageDidChange = Notification.Name("MacOSToolsLanguageDidChange")
}

@MainActor
final class AppManager: ObservableObject {
    static let shared = AppManager()

    weak var window: NSWindow?
    let rootTabView: RootTabView

    @Published var selectedTab: AppTab = .tools
    @Published var language: AppLanguage {
        didSet {
            guard oldValue != language else { return }
            defaults.set(language.rawValue, forKey: Self.languageKey)
            NotificationCenter.default.post(
                name: .macOSToolsLanguageDidChange,
                object: self
            )
        }
    }

    private let defaults: UserDefaults
    private static let languageKey = "interfaceLanguage"

    private init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.rootTabView = RootTabView()

        if let forcedValue = ProcessInfo.processInfo.environment["APP_LANGUAGE"],
           let forcedLanguage = AppLanguage(rawValue: forcedValue) {
            self.language = forcedLanguage
        } else if let storedValue = defaults.string(forKey: Self.languageKey),
                  let storedLanguage = AppLanguage(rawValue: storedValue) {
            self.language = storedLanguage
        } else {
            self.language = .chinese
        }
    }

    func localized(
        _ key: String,
        replacements: [String: String] = [:]
    ) -> String {
        var value = localizedValue(forKey: key)
        for (placeholder, replacement) in replacements {
            value = value.replacingOccurrences(of: placeholder, with: replacement)
        }
        return value
    }

    func setLanguage(_ language: AppLanguage) {
        self.language = language
    }

    func isChinese() -> Bool {
        language == .chinese
    }

    private func localizedValue(forKey key: String) -> String {
        guard
            let path = Bundle.main.path(forResource: language.rawValue, ofType: "lproj"),
            let bundle = Bundle(path: path)
        else {
            return key
        }

        return bundle.localizedString(forKey: key, value: key, table: nil)
    }
}

struct WindowAccessor: NSViewRepresentable {
    func makeNSView(context: Context) -> WindowProbeView {
        WindowProbeView()
    }

    func updateNSView(_ nsView: WindowProbeView, context: Context) {
        nsView.captureWindow()
    }
}

final class WindowProbeView: NSView {
    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        captureWindow()
    }

    func captureWindow() {
        AppManager.shared.window = window
    }
}
