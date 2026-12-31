import SwiftUI

struct CheckInSheet: View {
    @Environment(JournalStore.self) private var store
    @Environment(\.palette) private var palette
    @FocusState private var textFocused: Bool

    var body: some View {
        @Bindable var store = store
        VStack(alignment: .leading, spacing: 0) {
            Text(store.composerTimeLabel)
                .font(.system(size: 12).monospacedDigit())
                .foregroundStyle(palette.textTertiary)
                .padding(.bottom, 14)

            Text(store.checkInPromptMain)
                .font(.system(size: 26, weight: .regular, design: .serif))
                .foregroundStyle(palette.textPrimary)
            Text(store.checkInPromptSub)
                .font(.system(size: 26, weight: .regular, design: .serif))
                .foregroundStyle(palette.textSecondary)
                .padding(.bottom, 20)

            ZStack(alignment: .topLeading) {
                if store.composerText.isEmpty {
                    Text("e.g. A bit slow, coffee first. Then: answer emails.")
                        .font(.system(size: 15))
                        .foregroundStyle(palette.textTertiary)
                        .padding(.top, 8)
                        .allowsHitTesting(false)
                }
                TextEditor(text: $store.composerText)
                    .font(.system(size: 15))
                    .scrollContentBackground(.hidden)
                    .scrollIndicators(.hidden)
                    .focused($textFocused)
                    .frame(minHeight: 74)
            }
            .padding(.bottom, 10)
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(textFocused ? palette.accent : palette.divider)
                    .frame(height: 1)
            }

            Text("Tip: Press 1–5 when outside the text box to pick a mood, or ⌘↩ to save.")
                .font(.system(size: 12))
                .foregroundStyle(palette.textTertiary)
                .padding(.top, 8)
                .padding(.bottom, 22)

            HStack(spacing: 5) {
                Text("How do you feel?")
                Image(systemName: "sparkle")
                    .font(.system(size: 11))
            }
            .font(.system(size: 12.5))
            .foregroundStyle(palette.textSecondary)
            .padding(.bottom, 10)

            HStack(spacing: 10) {
                ForEach(Mood.allCases) { mood in
                    Button {
                        store.composerMood = mood
                    } label: {
                        VStack(spacing: 5) {
                            MoodFace(mood: mood, size: 24)
                                .foregroundStyle(store.composerMood == mood ? mood.color : palette.textTertiary)
                            Text(mood.label)
                                .font(.system(size: 11, weight: store.composerMood == mood ? .semibold : .regular))
                        }
                        .foregroundStyle(store.composerMood == mood ? palette.textPrimary : palette.textTertiary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(store.composerMood == mood ? palette.surface : palette.surfaceSubtle, in: RoundedRectangle(cornerRadius: 10))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(store.composerMood == mood ? mood.color : .clear, lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(mood.label)
                }
            }
            .padding(.bottom, 24)

            HStack {
                Text(store.isEditing ? "Editing \(store.composerTimeLabel) entry" : "")
                    .font(.system(size: 11.5))
                    .foregroundStyle(palette.textTertiary)
                Spacer()
                Button("Cancel") {
                    store.cancelCheckIn()
                }
                .buttonStyle(.plain)
                .font(.system(size: 12.5, weight: .medium))
                .padding(.horizontal, 12)
                .frame(height: 28)
                .background(palette.surface, in: Capsule())
                .overlay(Capsule().stroke(palette.pillBorder, lineWidth: 0.5))
                .keyboardShortcut(.cancelAction)

                Button("Done") {
                    store.saveCheckIn()
                }
                .buttonStyle(.plain)
                .font(.system(size: 12.5, weight: .medium))
                .foregroundStyle(palette.accentText)
                .padding(.horizontal, 12)
                .frame(height: 28)
                .background(palette.accent.opacity(store.canSaveCheckIn ? 1 : 0.45), in: Capsule())
                .disabled(!store.canSaveCheckIn)
                .keyboardShortcut(.return, modifiers: .command)
            }
        }
        .padding(26)
        .frame(width: 500)
        .background(palette.window)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                textFocused = true
            }
        }
        .background {
            ForEach(Mood.allCases) { mood in
                Button("") {
                    if !textFocused {
                        store.composerMood = mood
                    }
                }
                .keyboardShortcut(KeyEquivalent(Character("\(mood.rawValue)")), modifiers: [])
                .opacity(0)
            }
        }
    }
}
