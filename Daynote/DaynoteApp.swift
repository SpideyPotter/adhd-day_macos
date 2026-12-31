import SwiftUI

@main
struct DaynoteApp: App {
    @State private var store = JournalStore()

    var body: some Scene {
        Window("Daynote", id: "main") {
            ContentView()
                .environment(store)
                .frame(minWidth: 860, minHeight: 560)
        }
        .defaultSize(width: 1060, height: 720)
        .windowToolbarStyle(.unified)
        .commands {
            DaynoteCommands(store: store)
        }

        MenuBarExtra("Daynote", systemImage: "sun.max") {
            QuickCheckInView()
                .environment(store)
        }
        .menuBarExtraStyle(.window)
    }
}

struct DaynoteCommands: Commands {
    var store: JournalStore

    var body: some Commands {
        CommandGroup(replacing: .newItem) {
            Button("New Check-in") {
                store.openNewCheckIn()
            }
            .keyboardShortcut("n", modifiers: .command)
        }

        CommandMenu("Go") {
            Button("Today") { store.destination = .today }
                .keyboardShortcut("1", modifiers: .command)
            Button("Review") { store.destination = .review }
                .keyboardShortcut("2", modifiers: .command)
            Button("History") { store.destination = .history }
                .keyboardShortcut("3", modifiers: .command)
            Divider()
            Button("Search History") {
                store.destination = .history
            }
            .keyboardShortcut("k", modifiers: .command)
        }

        CommandGroup(replacing: .sidebar) {
            Button(store.sidebarVisible ? "Hide Sidebar" : "Show Sidebar") {
                store.sidebarVisible.toggle()
            }
            .keyboardShortcut("s", modifiers: .command)
        }

        CommandGroup(replacing: .appSettings) {
            Button("Settings…") {
                store.destination = .settings
            }
            .keyboardShortcut(",", modifiers: .command)
        }
    }
}
