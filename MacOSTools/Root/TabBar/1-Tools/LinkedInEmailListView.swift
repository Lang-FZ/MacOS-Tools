import AppKit
import SwiftUI

struct LinkedInEmailListView: View {
    @EnvironmentObject private var appManager: AppManager
    @State private var input = ""
    @State private var didCopy = false
    @State private var copyFeedbackTask: Task<Void, Never>?
    @FocusState private var isInputFocused: Bool

    private var entries: [String] {
        EmailListFormatter.entries(from: input)
    }

    private var formattedList: String {
        EmailListFormatter.format(entries: entries)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            helpBanner

            HStack(alignment: .top, spacing: 16) {
                inputPanel
                outputPanel
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            Text(appManager.localized("EmailList.Footer"))
                .font(.caption)
                .foregroundStyle(.tertiary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .navigationTitle(appManager.localized("Tools.EmailList.Title"))
        .onAppear {
            isInputFocused = true
        }
        .onChange(of: input) { _, _ in
            didCopy = false
        }
    }

    private var helpBanner: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "info.circle.fill")
                .foregroundStyle(Color.accentColor)
                .padding(.top, 1)

            Text(appManager.localized("EmailList.Description"))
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

    private var inputPanel: some View {
        VStack(spacing: 0) {
            panelHeader(
                titleKey: "EmailList.Input.Title",
                systemImage: "doc.on.clipboard",
                count: entries.count
            ) {
                Button {
                    input = ""
                    isInputFocused = true
                } label: {
                    Label(appManager.localized("EmailList.Clear"), systemImage: "xmark.circle")
                }
                .buttonStyle(.borderless)
                .disabled(input.isEmpty)
                .accessibilityIdentifier("emailList.clearButton")
            }

            Divider()

            ZStack(alignment: .topLeading) {
                if input.isEmpty {
                    Text(appManager.localized("EmailList.Input.Placeholder"))
                        .font(.system(.body, design: .monospaced))
                        .foregroundStyle(.tertiary)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }

                TextEditor(text: $input)
                    .font(.system(.body, design: .monospaced))
                    .scrollContentBackground(.hidden)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 5)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .focused($isInputFocused)
                    .accessibilityLabel(appManager.localized("EmailList.Input.Title"))
                    .accessibilityIdentifier("emailList.input")
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(Color(nsColor: .textBackgroundColor))
        }
        .emailListPanel()
    }

    private var outputPanel: some View {
        VStack(spacing: 0) {
            panelHeader(
                titleKey: "EmailList.Output.Title",
                systemImage: "text.quote",
                count: entries.count
            ) {
                Button(action: copyResult) {
                    Label(
                        appManager.localized(didCopy ? "EmailList.Copied" : "EmailList.Copy"),
                        systemImage: didCopy ? "checkmark" : "doc.on.doc"
                    )
                    .frame(minWidth: 104)
                }
                .buttonStyle(.borderedProminent)
                .disabled(formattedList.isEmpty)
                .accessibilityIdentifier("emailList.copyButton")
                .help(appManager.localized("EmailList.Copy"))
            }

            Divider()

            outputContent
        }
        .emailListPanel()
    }

    @ViewBuilder
    private var outputContent: some View {
        if formattedList.isEmpty {
            Text(appManager.localized("EmailList.Output.Placeholder"))
                .font(.callout)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(24)
                .background(Color(nsColor: .textBackgroundColor))
        } else {
            ScrollView {
                Text(formattedList)
                    .font(.system(.body, design: .monospaced))
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .accessibilityIdentifier("emailList.output")
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(nsColor: .textBackgroundColor))
        }
    }

    private func panelHeader<Trailing: View>(
        titleKey: String,
        systemImage: String,
        count: Int,
        @ViewBuilder trailing: () -> Trailing
    ) -> some View {
        HStack(spacing: 10) {
            Label(appManager.localized(titleKey), systemImage: systemImage)
                .font(.headline)

            Text(
                appManager.localized(
                    "EmailList.EntryCount",
                    replacements: ["{count}": count.formatted()]
                )
            )
            .font(.caption.monospacedDigit())
            .foregroundStyle(.secondary)

            Spacer(minLength: 8)

            trailing()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
    }

    private func copyResult() {
        guard !formattedList.isEmpty else { return }

        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(formattedList, forType: .string)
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
    func emailListPanel() -> some View {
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
