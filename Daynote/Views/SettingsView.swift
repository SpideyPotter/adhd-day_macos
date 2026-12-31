import SwiftUI

struct SettingsView: View {
    @Environment(JournalStore.self) private var store
    @Environment(\.palette) private var palette

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                settingsGroup("Appearance") {
                    settingsRow(
                        title: "Light or dark",
                        description: "Matches your macOS appearance setting when set to System."
                    ) {
                        Picker("Appearance", selection: appearanceBinding) {
                            ForEach(AppearanceMode.allCases) { mode in
                                Text(mode.label).tag(mode)
                            }
                        }
                        .pickerStyle(.segmented)
                        .frame(width: 210)
                        .labelsHidden()
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Theme")
                            .font(.system(size: 13.5, weight: .medium))
                            .foregroundStyle(palette.textPrimary)
                        HStack(spacing: 14) {
                            ForEach(ThemeID.allCases) { theme in
                                Button {
                                    store.selectTheme(theme)
                                } label: {
                                    VStack(spacing: 6) {
                                        ZStack(alignment: .bottomTrailing) {
                                            Circle()
                                                .fill(theme.swatchBackground)
                                                .frame(width: 48, height: 48)
                                                .overlay(
                                                    Circle().stroke(
                                                        store.settings.theme == theme ? palette.textPrimary : palette.cardBorder,
                                                        lineWidth: store.settings.theme == theme ? 2 : 1.5
                                                    )
                                                )
                                            Text("Aa")
                                                .font(.system(size: 16, design: .serif))
                                                .foregroundStyle(Color(hex: 0x211F1B))
                                                .frame(width: 48, height: 48)
                                            Circle()
                                                .fill(theme.swatchDot)
                                                .frame(width: 10, height: 10)
                                                .overlay(Circle().stroke(.white, lineWidth: 1.5))
                                                .offset(x: -6, y: -6)
                                        }
                                        Text(theme.label)
                                            .font(.system(size: 11.5, weight: store.settings.theme == theme ? .semibold : .regular))
                                            .foregroundStyle(store.settings.theme == theme ? palette.textPrimary : palette.textSecondary)
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 14)
                }

                settingsGroup("Reminders") {
                    settingsRow(
                        title: "Your day",
                        description: "Defines the active window for reminders and Review."
                    ) {
                        HStack(spacing: 8) {
                            Picker("Start", selection: dayStartBinding) {
                                ForEach(0..<24, id: \.self) { hour in
                                    Text(DaynoteFormat.hourLabel(hour)).tag(hour)
                                }
                            }
                            .labelsHidden()
                            .frame(width: 84)
                            Text("to")
                                .foregroundStyle(palette.textSecondary)
                            Picker("End", selection: dayEndBinding) {
                                ForEach(0..<24, id: \.self) { hour in
                                    Text(DaynoteFormat.hourLabel(hour)).tag(hour)
                                }
                            }
                            .labelsHidden()
                            .frame(width: 84)
                        }
                    }

                    toggleRow(
                        title: "Start of day",
                        description: "A kick-off when your day begins, unless you've already checked in.",
                        isOn: remindStartBinding
                    )
                    toggleRow(
                        title: "End of day",
                        description: "A look back at what you did when your day ends.",
                        isOn: remindEndBinding
                    )
                    toggleRow(
                        title: "Remind me to check in",
                        description: "A gentle reminder when it's been a while since your last check-in.",
                        isOn: remindIntervalBinding
                    )

                    settingsRow(title: "After", description: nil) {
                        Picker("After", selection: remindAfterBinding) {
                            ForEach(ReminderInterval.allCases) { interval in
                                Text(interval.rawValue).tag(interval)
                            }
                        }
                        .pickerStyle(.segmented)
                        .labelsHidden()
                    }
                }

                settingsGroup("Your data") {
                    settingsRow(
                        title: "Export journal",
                        description: "Save all your check-ins as a Markdown file, readable in any notes app."
                    ) {
                        Button("Export…") {
                            store.showExportSheet = true
                        }
                        .buttonStyle(.plain)
                        .font(.system(size: 12.5, weight: .medium))
                        .padding(.horizontal, 12)
                        .frame(height: 28)
                        .background(palette.surface, in: Capsule())
                        .overlay(Capsule().stroke(palette.pillBorder, lineWidth: 0.5))
                    }
                }
            }
            .frame(maxWidth: 660)
            .padding(.horizontal, 32)
            .padding(.top, 26)
            .padding(.bottom, 50)
            .frame(maxWidth: .infinity)
        }
    }

    private var appearanceBinding: Binding<AppearanceMode> {
        Binding(get: { store.settings.appearance }, set: { store.setAppearance($0) })
    }
    private var dayStartBinding: Binding<Int> {
        Binding(get: { store.settings.dayStart }, set: { store.setDayStart($0) })
    }
    private var dayEndBinding: Binding<Int> {
        Binding(get: { store.settings.dayEnd }, set: { store.setDayEnd($0) })
    }
    private var remindStartBinding: Binding<Bool> {
        Binding(get: { store.settings.remindStart }, set: { store.setRemindStart($0) })
    }
    private var remindEndBinding: Binding<Bool> {
        Binding(get: { store.settings.remindEnd }, set: { store.setRemindEnd($0) })
    }
    private var remindIntervalBinding: Binding<Bool> {
        Binding(get: { store.settings.remindIntervalOn }, set: { store.setRemindInterval($0) })
    }
    private var remindAfterBinding: Binding<ReminderInterval> {
        Binding(get: { store.settings.remindAfter }, set: { store.setRemindAfter($0) })
    }

    private func settingsGroup(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(palette.textSecondary)
                .padding(.leading, 6)
            VStack(spacing: 0) {
                content()
            }
            .background(palette.surface, in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.cardBorder, lineWidth: 0.5))
        }
    }

    private func settingsRow<Accessory: View>(title: String, description: String?, @ViewBuilder accessory: () -> Accessory) -> some View {
        HStack(alignment: .center, spacing: 16) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 13.5, weight: .medium))
                    .foregroundStyle(palette.textPrimary)
                if let description {
                    Text(description)
                        .font(.system(size: 12))
                        .foregroundStyle(palette.textSecondary)
                }
            }
            Spacer()
            accessory()
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .overlay(alignment: .bottom) {
            Rectangle().fill(palette.divider).frame(height: 0.5)
        }
    }

    private func toggleRow(title: String, description: String, isOn: Binding<Bool>) -> some View {
        settingsRow(title: title, description: description) {
            Toggle("", isOn: isOn)
                .toggleStyle(.switch)
                .labelsHidden()
                .tint(palette.accent)
        }
    }
}
