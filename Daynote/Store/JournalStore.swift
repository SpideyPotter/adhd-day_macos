import AppKit
import Foundation
import SwiftUI
import UniformTypeIdentifiers

@MainActor
@Observable
final class JournalStore {
    var destination: SidebarDestination = .today
    var sidebarVisible = true
    var searchQuery = ""
    var selectedHistoryID: String?
    var todayEntries: [CheckIn] = []
    var historyDays: [JournalDay] = []
    var settings: AppSettings = .default
    var currentDayID: String = DaynoteFormat.dayID(for: Date())
    var toastMessage: String?
    var showCheckInSheet = false
    var showExportSheet = false
    var editingEntryID: UUID?
    var composerText = ""
    var composerMood: Mood?
    var popoverMood: Mood = .okay
    var pendingDraftFromMenuBar = false

    private var toastTask: Task<Void, Never>?
    private var didSeedSampleHistory = false
    private let fileURL: URL
    private let now: () -> Date

    init(fileURL: URL? = nil, now: @escaping () -> Date = Date.init, seedSampleHistory: Bool = true) {
        self.now = now
        self.fileURL = fileURL ?? Self.defaultFileURL()
        load(seedSampleHistory: seedSampleHistory)
        rolloverIfNeeded()
        if selectedHistoryID == nil {
            selectedHistoryID = historyDays.sorted { $0.date > $1.date }.first?.id
        }
    }

    var todayDate: Date { now() }

    var todayLabel: String { DaynoteFormat.fullDate.string(from: todayDate) }

    var sortedTodayEntries: [CheckIn] {
        todayEntries.sorted { $0.timestamp < $1.timestamp }
    }

    var sortedHistoryDays: [JournalDay] {
        historyDays.sorted { $0.date > $1.date }
    }

    var filteredHistoryDays: [JournalDay] {
        let query = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !query.isEmpty else { return sortedHistoryDays }
        return sortedHistoryDays.filter { day in
            day.dateLabel.lowercased().contains(query)
                || day.entries.contains { $0.text.lowercased().contains(query) }
        }
    }

    var selectedHistoryDay: JournalDay? {
        let days = filteredHistoryDays
        if let selectedHistoryID, let match = days.first(where: { $0.id == selectedHistoryID }) {
            return match
        }
        return days.first
    }

    var toolbarTitle: String {
        switch destination {
        case .today: return "Today"
        case .review: return "Your day"
        case .history: return "History"
        case .settings: return "Settings"
        }
    }

    var toolbarSubtitle: String {
        switch destination {
        case .today, .review:
            return todayLabel
        case .history:
            let count = historyDays.count
            return "\(count) recorded day\(count == 1 ? "" : "s")"
        case .settings:
            return "Appearance, reminders & data"
        }
    }

    var isEditing: Bool { editingEntryID != nil }

    var canSaveCheckIn: Bool {
        !composerText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && composerMood != nil
    }

    var checkInPromptMain: String {
        if isEditing { return "Edit this check-in" }
        return todayEntries.isEmpty ? "How are you starting the day?" : "How is your day unfolding?"
    }

    var checkInPromptSub: String {
        if isEditing { return "Refine your note or mood." }
        return todayEntries.isEmpty ? "What comes first?" : "Pause for a quiet line."
    }

    var composerTimeLabel: String {
        if let editingEntryID, let entry = todayEntries.first(where: { $0.id == editingEntryID }) {
            return entry.timeLabel
        }
        return DaynoteFormat.time.string(from: now())
    }

    var markdown: String {
        MarkdownExport.build(today: todayEntries, todayDate: todayDate, history: historyDays)
    }

    func rolloverIfNeeded() {
        let todayID = DaynoteFormat.dayID(for: now())
        guard todayID != currentDayID else { return }
        if !todayEntries.isEmpty, let previousDate = DaynoteFormat.date(fromDayID: currentDayID) {
            upsertHistoryDay(JournalDay(id: currentDayID, date: previousDate, entries: todayEntries))
        }
        todayEntries = []
        currentDayID = todayID
        persist()
    }

    func openNewCheckIn(prefill: String = "", mood: Mood? = nil) {
        editingEntryID = nil
        composerText = prefill
        composerMood = mood
        showCheckInSheet = true
        destination = .today
    }

    func openEdit(_ entry: CheckIn) {
        editingEntryID = entry.id
        composerText = entry.text
        composerMood = entry.mood
        showCheckInSheet = true
    }

    func cancelCheckIn() {
        showCheckInSheet = false
        editingEntryID = nil
        composerText = ""
        composerMood = nil
        pendingDraftFromMenuBar = false
    }

    func saveCheckIn() {
        let text = composerText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let mood = composerMood, !text.isEmpty else { return }
        rolloverIfNeeded()

        if let editingEntryID, let index = todayEntries.firstIndex(where: { $0.id == editingEntryID }) {
            todayEntries[index].text = text
            todayEntries[index].mood = mood
            showToast("Check-in updated")
        } else {
            todayEntries.append(CheckIn(timestamp: now(), mood: mood, text: text))
            showToast(pendingDraftFromMenuBar ? "Saved from Menu Bar" : "Check-in saved")
        }

        cancelCheckIn()
        destination = .today
        persist()
        Task { await ReminderScheduler.reschedule(store: self) }
    }

    func saveQuickCheckIn(text: String, mood: Mood) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        rolloverIfNeeded()
        todayEntries.append(CheckIn(timestamp: now(), mood: mood, text: trimmed))
        destination = .today
        persist()
        showToast("Saved from Menu Bar")
        Task { await ReminderScheduler.reschedule(store: self) }
    }

    func deleteTodayEntry(_ id: UUID) {
        todayEntries.removeAll { $0.id == id }
        persist()
        showToast("Check-in removed")
        Task { await ReminderScheduler.reschedule(store: self) }
    }

    func selectTheme(_ theme: ThemeID) {
        settings.theme = theme
        persist()
        showToast("Theme set to \(theme.label)")
    }

    func toggleLightDark() {
        settings.appearance = resolvedDark(colorScheme: nil) ? .light : .dark
        persist()
    }

    func setAppearance(_ mode: AppearanceMode) {
        settings.appearance = mode
        persist()
    }

    func setDayStart(_ hour: Int) {
        settings.dayStart = hour
        persist()
        showToast("Day starts at \(DaynoteFormat.hourLabel(hour))")
        Task { await ReminderScheduler.reschedule(store: self) }
    }

    func setDayEnd(_ hour: Int) {
        settings.dayEnd = hour
        persist()
        showToast("Day ends at \(DaynoteFormat.hourLabel(hour))")
        Task { await ReminderScheduler.reschedule(store: self) }
    }

    func setRemindStart(_ value: Bool) {
        settings.remindStart = value
        persist()
        Task { await ReminderScheduler.reschedule(store: self) }
    }

    func setRemindEnd(_ value: Bool) {
        settings.remindEnd = value
        persist()
        Task { await ReminderScheduler.reschedule(store: self) }
    }

    func setRemindInterval(_ value: Bool) {
        settings.remindIntervalOn = value
        persist()
        Task { await ReminderScheduler.reschedule(store: self) }
    }

    func setRemindAfter(_ interval: ReminderInterval) {
        settings.remindAfter = interval
        persist()
        showToast("Reminder interval: \(interval.rawValue)")
        Task { await ReminderScheduler.reschedule(store: self) }
    }

    func resolvedDark(colorScheme: ColorScheme?) -> Bool {
        switch settings.appearance {
        case .light: return false
        case .dark: return true
        case .system:
            if let colorScheme { return colorScheme == .dark }
            return NSApp.effectiveAppearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
        }
    }

    func palette(colorScheme: ColorScheme?) -> Palette {
        Palette.make(theme: settings.theme, dark: resolvedDark(colorScheme: colorScheme))
    }

    func showToast(_ message: String) {
        toastMessage = message
        toastTask?.cancel()
        toastTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 2_200_000_000)
            guard !Task.isCancelled else { return }
            self?.toastMessage = nil
        }
    }

    func copyMarkdown() {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(markdown, forType: .string)
        showToast("Markdown copied")
    }

    func saveMarkdownFile() {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [UTType(filenameExtension: "md") ?? .plainText]
        panel.nameFieldStringValue = "daynote-journal.md"
        panel.canCreateDirectories = true
        panel.begin { [weak self] response in
            guard response == .OK, let url = panel.url, let self else { return }
            do {
                try self.markdown.write(to: url, atomically: true, encoding: .utf8)
                self.showToast("Saved daynote-journal.md")
            } catch {
                self.showToast("Could not save the Markdown file")
            }
        }
    }

    func persist() {
        let snapshot = JournalSnapshot(
            currentDayID: currentDayID,
            todayEntries: todayEntries,
            historyDays: historyDays,
            settings: settings,
            didSeedSampleHistory: didSeedSampleHistory
        )
        do {
            try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            let data = try JSONEncoder.daynote.encode(snapshot)
            try data.write(to: fileURL, options: .atomic)
        } catch {
            showToast("Could not save your journal")
        }
    }

    private func load(seedSampleHistory: Bool) {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            if seedSampleHistory {
                historyDays = SampleHistory.days()
                didSeedSampleHistory = true
                persist()
            }
            return
        }
        do {
            let data = try Data(contentsOf: fileURL)
            let snapshot = try JSONDecoder.daynote.decode(JournalSnapshot.self, from: data)
            currentDayID = snapshot.currentDayID
            todayEntries = snapshot.todayEntries
            historyDays = snapshot.historyDays
            settings = snapshot.settings
            didSeedSampleHistory = snapshot.didSeedSampleHistory
        } catch {
            if seedSampleHistory {
                historyDays = SampleHistory.days()
                didSeedSampleHistory = true
            }
        }
    }

    private func upsertHistoryDay(_ day: JournalDay) {
        if let index = historyDays.firstIndex(where: { $0.id == day.id }) {
            historyDays[index] = day
        } else {
            historyDays.append(day)
        }
    }

    private static func defaultFileURL() -> URL {
        let root = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSTemporaryDirectory())
        return root.appendingPathComponent("Daynote", isDirectory: true).appendingPathComponent("journal.json")
    }
}

enum SampleHistory {
    static func days() -> [JournalDay] {
        let calendar = Calendar.current
        func date(_ year: Int, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int) -> Date {
            calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute)) ?? Date()
        }
        let monday = date(2026, 12, 21, 0, 0)
        let sunday = date(2026, 12, 20, 0, 0)
        return [
            JournalDay(
                id: "2026-12-21",
                date: monday,
                entries: [
                    CheckIn(timestamp: date(2026, 12, 21, 11, 46), mood: .low, text: "Started my day scrolling Instagram instead of jumping into work."),
                    CheckIn(timestamp: date(2026, 12, 21, 18, 39), mood: .good, text: "Solved the 1134 contest problems")
                ]
            ),
            JournalDay(
                id: "2026-12-20",
                date: sunday,
                entries: [
                    CheckIn(timestamp: date(2026, 12, 20, 14, 20), mood: .good, text: "Just finished two pointers from 1st sheet — feeling steady.")
                ]
            )
        ]
    }
}

private extension JSONEncoder {
    static let daynote: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return encoder
    }()
}

private extension JSONDecoder {
    static let daynote: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()
}
