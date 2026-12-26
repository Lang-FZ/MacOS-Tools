import AppKit
import SwiftUI

struct EmailListComparisonView: View {
    @EnvironmentObject private var appManager: AppManager
    @State private var originalInput = ""
    @State private var fetchedInput = ""
    @State private var didCopy = false
    @State private var copyFeedbackTask: Task<Void, Never>?
    @FocusState private var focusedField: Field?

    private enum Field: Hashable {
        case original
        case fetched
    }

    private var comparisonResult: EmailListComparisonResult {
        EmailListComparison.compare(original: originalInput, fetched: fetchedInput)
    }

    var body: some View {
        let result = comparisonResult

        VStack(alignment: .leading, spacing: 16) {
            helpBanner

            HStack(alignment: .top, spacing: 16) {
                originalPanel(count: result.originalCount)
                fetchedPanel(count: result.fetchedCount)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            missingPanel(result)
                .frame(height: 190)
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .navigationTitle(appManager.localized("Tools.EmailListComparison.Title"))
        .onAppear {
            focusedField = .original
        }
        .onChange(of: originalInput) { _, _ in
            didCopy = false
        }
        .onChange(of: fetchedInput) { _, _ in
            didCopy = false
        }
    }

    private var helpBanner: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "info.circle.fill")
                .foregroundStyle(Color.accentColor)
                .padding(.top, 1)

            Text(appManager.localized("EmailCompare.Description"))
                .font(.callout)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .background(
            Color.accentColor.opacity(0.08),
            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(Color.accentColor.opacity(0.16))
        }
    }

    private func originalPanel(count: Int) -> some View {
        inputPanel(
            titleKey: "EmailCompare.Original.Title",
            placeholderKey: "EmailCompare.Original.Placeholder",
            systemImage: "list.bullet.rectangle",
            text: $originalInput,
            count: count,
            field: .original,
            clearIdentifier: "emailCompare.clearOriginal",
            inputIdentifier: "emailCompare.originalInput"
        )
    }

    private func fetchedPanel(count: Int) -> some View {
        inputPanel(
            titleKey: "EmailCompare.Fetched.Title",
            placeholderKey: "EmailCompare.Fetched.Placeholder",
            systemImage: "doc.text.magnifyingglass",
            text: $fetchedInput,
            count: count,
            field: .fetched,
            clearIdentifier: "emailCompare.clearFetched",
            inputIdentifier: "emailCompare.fetchedInput"
        )
    }

    private func inputPanel(
        titleKey: String,
        placeholderKey: String,
        systemImage: String,
        text: Binding<String>,
        count: Int,
        field: Field,
        clearIdentifier: String,
        inputIdentifier: String
    ) -> some View {
        VStack(spacing: 0) {
            panelHeader(
                titleKey: titleKey,
                systemImage: systemImage,
                countText: appManager.localized(
                    "EmailCompare.EntryCount",
                    replacements: ["{count}": count.formatted()]
                )
            ) {
                Button {
                    text.wrappedValue = ""
                    focusedField = field
                } label: {
                    Label(appManager.localized("EmailCompare.Clear"), systemImage: "xmark.circle")
                }
                .buttonStyle(.borderless)
                .disabled(text.wrappedValue.isEmpty)
                .accessibilityIdentifier(clearIdentifier)
            }

            Divider()

            ZStack(alignment: .topLeading) {
                if text.wrappedValue.isEmpty {
                    Text(appManager.localized(placeholderKey))
                        .font(.system(.body, design: .monospaced))
                        .foregroundStyle(.tertiary)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }

                TextEditor(text: text)
                    .font(.system(.body, design: .monospaced))
                    .scrollContentBackground(.hidden)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 5)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .focused($focusedField, equals: field)
                    .accessibilityLabel(appManager.localized(titleKey))
                    .accessibilityIdentifier(inputIdentifier)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(Color(nsColor: .textBackgroundColor))
        }
        .comparisonPanel()
    }

    private func missingPanel(_ result: EmailListComparisonResult) -> some View {
        let hasOriginal = result.originalCount > 0
        let missingEmails = result.missingEmails

        return VStack(spacing: 0) {
            panelHeader(
                titleKey: "EmailCompare.Missing.Title",
                systemImage: "exclamationmark.triangle",
                countText: hasOriginal
                    ? appManager.localized(
                        "EmailCompare.MissingCount",
                        replacements: ["{count}": missingEmails.count.formatted()]
                    )
                    : nil
            ) {
                Button(action: copyMissingEmails) {
                    Label(
                        appManager.localized(didCopy ? "EmailCompare.Copied" : "EmailCompare.Copy"),
                        systemImage: didCopy ? "checkmark" : "doc.on.doc"
                    )
                    .frame(minWidth: 124)
                }
                .buttonStyle(.borderedProminent)
                .disabled(missingEmails.isEmpty)
                .accessibilityIdentifier("emailCompare.copyButton")
                .help(appManager.localized("EmailCompare.Copy"))
            }

            Divider()

            missingContent(result)
        }
        .comparisonPanel()
    }

    @ViewBuilder
    private func missingContent(_ result: EmailListComparisonResult) -> some View {
        if result.originalCount == 0 {
            Text(appManager.localized("EmailCompare.Placeholder"))
                .font(.callout)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(24)
                .background(Color(nsColor: .textBackgroundColor))
        } else if result.missingEmails.isEmpty {
            VStack(spacing: 10) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundStyle(.green)

                Text(appManager.localized("EmailCompare.NoMissing"))
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(18)
            .background(Color(nsColor: .textBackgroundColor))
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("emailCompare.noMissing")
        } else {
            ScrollView {
                Text(result.missingEmails.joined(separator: "\n"))
                    .font(.system(.body, design: .monospaced))
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .accessibilityIdentifier("emailCompare.missingOutput")
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(nsColor: .textBackgroundColor))
        }
    }

    private func panelHeader<Trailing: View>(
        titleKey: String,
        systemImage: String,
        countText: String?,
        @ViewBuilder trailing: () -> Trailing
    ) -> some View {
        HStack(spacing: 10) {
            Label(appManager.localized(titleKey), systemImage: systemImage)
                .font(.headline)

            if let countText {
                Text(countText)
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 8)

            trailing()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
    }

    private func copyMissingEmails() {
        let missingEmails = comparisonResult.missingEmails
        guard !missingEmails.isEmpty else { return }

        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(missingEmails.joined(separator: "\n"), forType: .string)
        didCopy = true

        copyFeedbackTask?.cancel()
        copyFeedbackTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 1_600_000_000)
            guard !Task.isCancelled else { return }
            didCopy = false
        }
    }
}

private extension View {
    func comparisonPanel() -> some View {
        self
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(nsColor: .controlBackgroundColor))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(Color.secondary.opacity(0.18))
            }
    }
}
