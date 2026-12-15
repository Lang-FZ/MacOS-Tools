import SwiftUI

struct GroupDetailView: View {
    let group: CategoryGroup
    @EnvironmentObject private var appManager: AppManager

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()

            Table(group.records) {
                TableColumn(appManager.localized("CSV.Table.ID")) { record in
                    Text(record.courseID)
                        .font(.system(.body, design: .monospaced))
                        .textSelection(.enabled)
                }
                .width(min: 70, ideal: 95, max: 150)

                TableColumn(appManager.localized("CSV.Table.CourseName")) { record in
                    Text(record.name)
                        .lineLimit(2)
                        .help(record.name)
                }
                .width(min: 300, ideal: 480)

                TableColumn(appManager.localized("CSV.Table.Category")) { record in
                    Text(record.category)
                        .lineLimit(1)
                }
                .width(min: 140, ideal: 185, max: 260)

                TableColumn(appManager.localized("CSV.Table.Subcategory")) { record in
                    Text(record.subcategory)
                        .lineLimit(1)
                }
                .width(min: 160, ideal: 220, max: 320)
            }
            .tableStyle(.inset(alternatesRowBackgrounds: false))
        }
        .navigationTitle(group.subcategory)
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 16) {
            VStack(alignment: .leading, spacing: 5) {
                Text(group.category)
                    .font(.callout)
                    .foregroundStyle(.secondary)

                Text(group.subcategory)
                    .font(.title2.weight(.semibold))
            }

            Spacer()

            Text(
                appManager.localized(
                    "CSV.Stats.RecordCount",
                    replacements: ["{count}": group.count.formatted()]
                )
            )
                .font(.callout.weight(.medium))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.secondary.opacity(0.12), in: Capsule())
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }
}
