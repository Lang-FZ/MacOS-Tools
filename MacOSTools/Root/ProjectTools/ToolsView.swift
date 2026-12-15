import SwiftUI

struct ToolsView: View {
    @EnvironmentObject private var store: CSVStore
    @EnvironmentObject private var appManager: AppManager

    var body: some View {
        NavigationStack {
            List {
                Section {
                    NavigationLink {
                        CSVStatsToolView()
                    } label: {
                        ToolRow(status: loadedStatus)
                    }
                    .accessibilityIdentifier("tool.csvStats")
                } header: {
                    Text(appManager.localized("Tools.Available"))
                } footer: {
                    Text(appManager.localized("Tools.LocalOnly"))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .listStyle(.inset)
            .navigationTitle(appManager.localized("TabBar.Tools"))
        }
    }

    private var loadedStatus: String? {
        guard let stats = store.stats else { return nil }
        return appManager.localized(
            "Tools.CSV.Loaded",
            replacements: ["{count}": stats.records.count.formatted()]
        )
    }
}

private struct ToolRow: View {
    let status: String?
    @EnvironmentObject private var appManager: AppManager

    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.accentColor,
                                Color.accentColor.opacity(0.68)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                Image(systemName: "tablecells")
                    .font(.system(size: 21, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .frame(width: 48, height: 48)

            VStack(alignment: .leading, spacing: 4) {
                Text(appManager.localized("Tools.CSV.Title"))
                    .font(.headline)

                Text(appManager.localized("Tools.CSV.Subtitle"))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)

                if let status {
                    Text(status)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer(minLength: 0)

            Image(systemName: "chevron.right")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 2)
    }
}
