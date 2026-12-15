import Combine
import Foundation

@MainActor
final class CSVStore: ObservableObject {
    @Published private(set) var stats: CategoryStats?
    @Published private(set) var isLoading = false
    @Published var error: AppError?

    private var loadTask: Task<Void, Never>?

    func importFile(from url: URL) {
        guard url.pathExtension.lowercased() == "csv" else {
            error = .invalidFileType
            return
        }

        error = nil
        stats = nil
        isLoading = true
        loadTask?.cancel()

        loadTask = Task { [weak self] in
            let outcome = await Self.load(url: url)
            guard let self, !Task.isCancelled else { return }

            if let stats = outcome.stats {
                self.stats = stats
            } else {
                self.error = outcome.error
            }
            self.isLoading = false
        }
    }

    func reportPickerError(_ error: Error) {
        let nsError = error as NSError
        if nsError.domain == NSCocoaErrorDomain, nsError.code == NSUserCancelledError {
            return
        }
        self.error = .filePicker
    }

    private nonisolated static func load(url: URL) async -> LoadOutcome {
        await Task.detached(priority: .userInitiated) {
            let isScoped = url.startAccessingSecurityScopedResource()
            defer {
                if isScoped {
                    url.stopAccessingSecurityScopedResource()
                }
            }

            do {
                return LoadOutcome(stats: try CSVParser.load(from: url), error: nil)
            } catch let error as CSVImportError {
                return LoadOutcome(stats: nil, error: .csv(error))
            } catch {
                return LoadOutcome(stats: nil, error: .csv(.unreadable))
            }
        }.value
    }
}

private struct LoadOutcome: Sendable {
    let stats: CategoryStats?
    let error: AppError?
}
