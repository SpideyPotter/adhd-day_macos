import SwiftUI

struct ContentView: View {
    @Environment(JournalStore.self) private var store
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        @Bindable var store = store
        let palette = store.palette(colorScheme: colorScheme)

        NavigationSplitView(columnVisibility: columnVisibility) {
            SidebarView()
                .navigationSplitViewColumnWidth(min: 200, ideal: 224, max: 260)
        } detail: {
            DetailPane()
        }
        .navigationSplitViewStyle(.balanced)
        .background(palette.window)
        .environment(\.palette, palette)
        .preferredColorScheme(preferredScheme)
        .tint(palette.accent)
        .sheet(isPresented: $store.showCheckInSheet) {
            CheckInSheet()
                .environment(store)
                .environment(\.palette, palette)
        }
        .sheet(isPresented: $store.showExportSheet) {
            ExportSheet()
                .environment(store)
                .environment(\.palette, palette)
        }
        .overlay(alignment: .bottom) {
            if let toast = store.toastMessage {
                Text(toast)
                    .font(.system(size: 12.5, weight: .medium))
                    .foregroundStyle(palette.window)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(palette.textPrimary, in: Capsule())
                    .padding(.bottom, 22)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.easeOut(duration: 0.18), value: store.toastMessage)
        .onAppear {
            store.rolloverIfNeeded()
            Task { await ReminderScheduler.reschedule(store: store) }
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            store.rolloverIfNeeded()
        }
    }

    private var preferredScheme: ColorScheme? {
        switch store.settings.appearance {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }

    private var columnVisibility: Binding<NavigationSplitViewVisibility> {
        Binding(
            get: { store.sidebarVisible ? .all : .detailOnly },
            set: { store.sidebarVisible = $0 != .detailOnly }
        )
    }
}

private struct DetailPane: View {
    @Environment(JournalStore.self) private var store
    @Environment(\.palette) private var palette

    var body: some View {
        VStack(spacing: 0) {
            Group {
                switch store.destination {
                case .today:
                    TodayView()
                case .review:
                    ReviewView()
                case .history:
                    HistoryView()
                case .settings:
                    SettingsView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(palette.window)
        .navigationTitle(store.toolbarTitle)
        .navigationSubtitle(store.toolbarSubtitle)
        .toolbarBackground(palette.toolbar, for: .windowToolbar)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                CheckInToolbarButton()
            }
        }
    }
}

struct CheckInToolbarButton: View {
    @Environment(JournalStore.self) private var store
    @Environment(\.palette) private var palette

    var body: some View {
        Button {
            store.openNewCheckIn()
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "plus")
                    .font(.system(size: 11, weight: .bold))
                Text("Check in")
                    .font(.system(size: 12.5, weight: .medium))
                Text("⌘N")
                    .font(.system(size: 10.5))
                    .opacity(0.85)
            }
        }
        .buttonStyle(.borderedProminent)
        .tint(palette.accent)
        .help("New check-in (⌘N)")
    }
}
