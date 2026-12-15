import AppKit
import SwiftUI
import UniformTypeIdentifiers

struct CSVStatsToolView: View {
    @EnvironmentObject private var store: CSVStore
    @EnvironmentObject private var appManager: AppManager
    @State private var isShowingFileImporter = false
    @State private var isDropTargeted = false

    var body: some View {
        content
            .navigationTitle(appManager.localized("Tools.CSV.Title"))
            .fileImporter(
                isPresented: $isShowingFileImporter,
                allowedContentTypes: [.commaSeparatedText],
                allowsMultipleSelection: false
            ) { result in
                switch result {
                case .success(let urls):
                    if let url = urls.first {
                        store.importFile(from: url)
                    }
                case .failure(let error):
                    store.reportPickerError(error)
                }
            }
    }

    @ViewBuilder
    private var content: some View {
        if store.isLoading {
            loadingView
        } else if let stats = store.stats {
            LoadedStatsView(stats: stats) {
                isShowingFileImporter = true
            }
        } else {
            emptyState
        }
    }

    private var loadingView: some View {
        VStack(spacing: 12) {
            ProgressView()
                .controlSize(.regular)
            Text(appManager.localized("CSV.Loading"))
                .font(.callout)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var emptyState: some View {
        VStack(spacing: 18) {
            Spacer(minLength: 20)

            VStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(Color.accentColor.opacity(0.12))

                    Image(systemName: "tablecells")
                        .font(.system(size: 38, weight: .semibold))
                        .foregroundStyle(Color.accentColor)
                }
                .frame(width: 86, height: 86)

                VStack(spacing: 7) {
                    Text(appManager.localized("CSV.Choose.Title"))
                        .font(.title2.weight(.semibold))

                    Text(appManager.localized("CSV.Choose.Description"))
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .lineSpacing(3)
                }

                Button {
                    isShowingFileImporter = true
                } label: {
                    Label(appManager.localized("CSV.Choose.Button"), systemImage: "folder")
                        .frame(minWidth: 150)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)

                Label(appManager.localized("CSV.Choose.DropHint"), systemImage: "tray.and.arrow.down")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 48)
            .padding(.vertical, 36)
            .frame(maxWidth: 620)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(isDropTargeted ? Color.accentColor.opacity(0.08) : Color(nsColor: .controlBackgroundColor))
            )
            .overlay {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(
                        isDropTargeted ? Color.accentColor : Color.secondary.opacity(0.32),
                        style: StrokeStyle(lineWidth: 1.5, dash: [7, 6])
                    )
            }

            if let error = store.error {
                errorBanner(error.localizedMessage(using: appManager))
            }

            Spacer(minLength: 20)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(24)
        .dropDestination(for: URL.self) { urls, _ in
            guard let url = urls.first else { return false }
            store.importFile(from: url)
            return true
        } isTargeted: { isDropTargeted in
            self.isDropTargeted = isDropTargeted
        }
    }

    private func errorBanner(_ message: String) -> some View {
        HStack(spacing: 9) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)

            Text(message)
                .font(.callout)
                .foregroundStyle(.primary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 13)
        .padding(.vertical, 10)
        .frame(maxWidth: 560, alignment: .leading)
        .background(Color.orange.opacity(0.1), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .strokeBorder(Color.orange.opacity(0.28))
        }
    }
}

private struct LoadedStatsView: View {
    let stats: CategoryStats
    let onChooseFile: () -> Void
    @EnvironmentObject private var appManager: AppManager

    var body: some View {
        VStack(spacing: 0) {
            summaryBar
            Divider()
            List {
                Section {
                    ForEach(stats.groups) { group in
                        NavigationLink {
                            GroupDetailView(group: group)
                        } label: {
                            GroupRow(group: group)
                        }
                    }
                } header: {
                    HStack {
                        Text(appManager.localized("CSV.Combinations.Section"))
                        Spacer()
                        Text(
                            appManager.localized(
                                "CSV.Stats.GroupCount",
                                replacements: ["{count}": stats.groups.count.formatted()]
                            )
                        )
                    }
                    .font(.subheadline.weight(.medium))
                } footer: {
                    Text(appManager.localized("CSV.Combinations.Footer"))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .listStyle(.inset)
        }
    }

    private var summaryBar: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color.accentColor.opacity(0.12))

                Image(systemName: "doc.text.fill")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Color.accentColor)
            }
            .frame(width: 42, height: 42)

            VStack(alignment: .leading, spacing: 3) {
                Text(stats.fileName)
                    .font(.headline)
                    .lineLimit(1)
                    .truncationMode(.middle)

                Text(
                    appManager.localized(
                        "CSV.Stats.Summary",
                        replacements: [
                            "{records}": stats.records.count.formatted(),
                            "{groups}": stats.groups.count.formatted()
                        ]
                    )
                )
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 16)

            Button(appManager.localized("CSV.Change.Button"), action: onChooseFile)
                .buttonStyle(.bordered)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
    }
}

private struct GroupRow: View {
    let group: CategoryGroup

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(group.subcategory)
                    .font(.body.weight(.medium))
                    .lineLimit(1)

                Text(group.category)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 12)

            Text(group.count.formatted())
                .font(.callout.monospacedDigit().weight(.medium))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 9)
                .padding(.vertical, 4)
                .background(Color.secondary.opacity(0.12), in: Capsule())

            Image(systemName: "chevron.right")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 4)
    }
}
