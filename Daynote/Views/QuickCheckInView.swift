import AppKit
import SwiftUI

struct QuickCheckInView: View {
    @Environment(JournalStore.self) private var store
    @Environment(\.colorScheme) private var colorScheme
    @State private var text = ""
    @FocusState private var focused: Bool

    var body: some View {
        let palette = store.palette(colorScheme: colorScheme)
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Quick Check-in")
                    .font(.system(size: 12.5, weight: .semibold))
                    .foregroundStyle(palette.textPrimary)
                Spacer()
                Text(DaynoteFormat.time.string(from: Date()))
                    .font(.system(size: 12.5).monospacedDigit())
                    .foregroundStyle(palette.textTertiary)
            }

            TextField("How is your moment going?", text: $text)
                .textFieldStyle(.plain)
                .font(.system(size: 13))
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .background(palette.surface, in: RoundedRectangle(cornerRadius: 8))
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(focused ? palette.accent : palette.cardBorder, lineWidth: 0.5))
                .focused($focused)

            HStack(spacing: 4) {
                ForEach(Mood.allCases) { mood in
                    Button {
                        store.popoverMood = mood
                    } label: {
                        MoodFace(mood: mood, size: 18)
                            .foregroundStyle(store.popoverMood == mood ? mood.color : palette.textTertiary)
                            .frame(maxWidth: .infinity)
                            .frame(height: 30)
                            .background(store.popoverMood == mood ? palette.surface : palette.surfaceSubtle, in: RoundedRectangle(cornerRadius: 7))
                            .overlay(
                                RoundedRectangle(cornerRadius: 7)
                                    .stroke(store.popoverMood == mood ? mood.color : .clear, lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                    .help(mood.label)
                }
            }

            HStack {
                Button("Open full sheet") {
                    store.openNewCheckIn(prefill: text, mood: store.popoverMood)
                    store.pendingDraftFromMenuBar = true
                    text = ""
                    NSApp.activate(ignoringOtherApps: true)
                    if let window = NSApp.windows.first(where: { $0.title == "Daynote" || $0.identifier?.rawValue == "main" }) {
                        window.makeKeyAndOrderFront(nil)
                    }
                }
                .buttonStyle(.plain)
                .font(.system(size: 11.5))
                .foregroundStyle(palette.textTertiary)

                Spacer()

                Button("Save") {
                    store.saveQuickCheckIn(text: text, mood: store.popoverMood)
                    text = ""
                }
                .buttonStyle(.plain)
                .font(.system(size: 12.5, weight: .medium))
                .foregroundStyle(palette.accentText)
                .padding(.horizontal, 12)
                .frame(height: 28)
                .background(palette.accent.opacity(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.45 : 1), in: Capsule())
                .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .padding(14)
        .frame(width: 300)
        .background(palette.window)
        .environment(\.palette, palette)
        .preferredColorScheme(preferredScheme)
        .onAppear { focused = true }
    }

    private var preferredScheme: ColorScheme? {
        switch store.settings.appearance {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}
