import SwiftUI

struct SidebarView: View {
    @Environment(JournalStore.self) private var store
    @Environment(\.palette) private var palette
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Daynote")
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundStyle(palette.textTertiary)
                Spacer()
            }
            .padding(.horizontal, 16)
            .frame(height: 36)

            ScrollView {
                VStack(alignment: .leading, spacing: 2) {
                    sectionLabel("Journal")
                    navItem(.today, badge: "\(store.todayEntries.count)")
                    navItem(.review)
                    navItem(.history, badge: "\(store.historyDays.count)")

                    sectionLabel("Preferences")
                    navItem(.settings, trailing: "⌘,")
                }
                .padding(.horizontal, 10)
                .padding(.bottom, 10)
            }

            VStack(spacing: 6) {
                HStack {
                    Text("Theme")
                    Spacer()
                    HStack(spacing: 6) {
                        ForEach(ThemeID.allCases) { theme in
                            Button {
                                store.selectTheme(theme)
                            } label: {
                                Circle()
                                    .fill(theme.swatchDot)
                                    .frame(width: 14, height: 14)
                                    .overlay {
                                        Circle()
                                            .stroke(store.settings.theme == theme ? palette.textPrimary : .clear, lineWidth: 1.5)
                                    }
                            }
                            .buttonStyle(.plain)
                            .help(theme.label)
                        }
                    }
                }
                HStack {
                    Text("Appearance")
                    Spacer()
                    Button(store.resolvedDark(colorScheme: colorScheme) ? "Dark" : "Light") {
                        store.toggleLightDark()
                    }
                    .buttonStyle(.plain)
                    .fontWeight(.medium)
                    .foregroundStyle(palette.textPrimary)
                    .accessibilityLabel("Toggle appearance")
                }
            }
            .font(.system(size: 11.5))
            .foregroundStyle(palette.textSecondary)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .overlay(alignment: .top) {
                Rectangle().fill(palette.sidebarBorder).frame(height: 0.5)
            }
        }
        .background(palette.sidebar)
    }

    private func sectionLabel(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(palette.textTertiary)
            .padding(.horizontal, 10)
            .padding(.top, 12)
            .padding(.bottom, 4)
    }

    private func navItem(_ destination: SidebarDestination, badge: String? = nil, trailing: String? = nil) -> some View {
        let active = store.destination == destination
        return Button {
            store.destination = destination
        } label: {
            HStack(spacing: 9) {
                Image(systemName: destination.symbol)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(active ? palette.accent : palette.textSecondary)
                    .frame(width: 16)
                Text(destination.title)
                    .font(.system(size: 13, weight: active ? .semibold : .medium))
                    .foregroundStyle(palette.textPrimary)
                Spacer()
                if let badge {
                    Text(badge)
                        .font(.system(size: 11, weight: .medium).monospacedDigit())
                        .foregroundStyle(palette.textSecondary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 1)
                        .background(palette.badge, in: Capsule())
                }
                if let trailing {
                    Text(trailing)
                        .font(.system(size: 10.5))
                        .foregroundStyle(palette.textTertiary)
                        .padding(.horizontal, 4)
                        .padding(.vertical, 1)
                        .background(palette.surfaceHover, in: RoundedRectangle(cornerRadius: 4))
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(active ? palette.surfaceSelected : .clear, in: RoundedRectangle(cornerRadius: 7))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(destination.title)
    }
}
