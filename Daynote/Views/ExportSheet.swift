import SwiftUI

struct ExportSheet: View {
    @Environment(JournalStore.self) private var store
    @Environment(\.palette) private var palette

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("EXPORT JOURNAL")
                .font(.system(size: 12).monospacedDigit())
                .foregroundStyle(palette.textTertiary)
                .padding(.bottom, 14)
            Text("Markdown export ready")
                .font(.system(size: 22, weight: .regular, design: .serif))
                .foregroundStyle(palette.textPrimary)
                .padding(.bottom, 6)
            Text("Readable in Apple Notes, Obsidian, Bear, or any plain-text editor.")
                .font(.system(size: 13))
                .foregroundStyle(palette.textSecondary)

            ScrollView {
                Text(store.markdown)
                    .font(.system(size: 11.5, design: .monospaced))
                    .foregroundStyle(palette.textPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .textSelection(.enabled)
            }
            .padding(12)
            .frame(maxHeight: 220)
            .background(palette.surfaceSubtle, in: RoundedRectangle(cornerRadius: 9))
            .overlay(RoundedRectangle(cornerRadius: 9).stroke(palette.cardBorder, lineWidth: 0.5))
            .padding(.vertical, 12)

            HStack {
                Button("Copy Markdown") {
                    store.copyMarkdown()
                }
                .buttonStyle(.plain)
                .font(.system(size: 12.5, weight: .medium))
                .padding(.horizontal, 12)
                .frame(height: 28)
                .background(palette.surface, in: Capsule())
                .overlay(Capsule().stroke(palette.pillBorder, lineWidth: 0.5))

                Spacer()

                Button("Close") {
                    store.showExportSheet = false
                }
                .buttonStyle(.plain)
                .font(.system(size: 12.5, weight: .medium))
                .padding(.horizontal, 12)
                .frame(height: 28)
                .background(palette.surface, in: Capsule())
                .overlay(Capsule().stroke(palette.pillBorder, lineWidth: 0.5))
                .keyboardShortcut(.cancelAction)

                Button("Save .md") {
                    store.saveMarkdownFile()
                }
                .buttonStyle(.plain)
                .font(.system(size: 12.5, weight: .medium))
                .foregroundStyle(palette.accentText)
                .padding(.horizontal, 12)
                .frame(height: 28)
                .background(palette.accent, in: Capsule())
            }
        }
        .padding(26)
        .frame(width: 520)
        .background(palette.window)
    }
}
