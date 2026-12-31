import XCTest
@testable import Daynote

@MainActor
final class JournalStoreTests: XCTestCase {
    func testMarkdownIncludesTodayAndHistory() {
        let markdown = MarkdownExport.build(
            today: [CheckIn(timestamp: date(2026, 12, 31, 9, 15), mood: .okay, text: "Coffee first")],
            todayDate: date(2026, 12, 31, 9, 15),
            history: SampleHistory.days()
        )
        XCTAssertTrue(markdown.contains("# Daynote Journal Export"))
        XCTAssertTrue(markdown.contains("Coffee first"))
        XCTAssertTrue(markdown.contains("Monday, 21 December, 2026"))
        XCTAssertTrue(markdown.contains("Solved the 1134 contest problems"))
    }

    func testMoodSegmentsSpanUntilNextCheckIn() {
        let entries = [
            CheckIn(timestamp: date(2026, 12, 21, 11, 46), mood: .low, text: "Start"),
            CheckIn(timestamp: date(2026, 12, 21, 18, 39), mood: .good, text: "Later")
        ]
        let segments = MoodTimeline.segments(from: entries, fallbackEndMin: 18 * 60 + 39 + 25)
        XCTAssertEqual(segments.count, 2)
        XCTAssertEqual(segments[0].startMin, 11 * 60 + 46)
        XCTAssertEqual(segments[0].endMin, 18 * 60 + 39)
        XCTAssertEqual(segments[1].mood, .good)
    }

    func testSavingCheckInPersistsAndUpdatesToday() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("daynote-\(UUID().uuidString).json")
        let store = JournalStore(fileURL: url, now: { self.date(2026, 12, 31, 10, 5) }, seedSampleHistory: true)
        store.openNewCheckIn()
        store.composerText = "A quiet morning"
        store.composerMood = .good
        store.saveCheckIn()

        XCTAssertEqual(store.todayEntries.count, 1)
        XCTAssertEqual(store.todayEntries.first?.text, "A quiet morning")
        XCTAssertEqual(store.historyDays.count, 2)

        let reloaded = JournalStore(fileURL: url, now: { self.date(2026, 12, 31, 11, 0) }, seedSampleHistory: false)
        XCTAssertEqual(reloaded.todayEntries.count, 1)
        XCTAssertEqual(reloaded.todayEntries.first?.mood, .good)
    }

    func testDayRolloverMovesTodayIntoHistory() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("daynote-\(UUID().uuidString).json")
        var current = date(2026, 12, 31, 21, 0)
        let store = JournalStore(fileURL: url, now: { current }, seedSampleHistory: false)
        store.openNewCheckIn()
        store.composerText = "Late note"
        store.composerMood = .low
        store.saveCheckIn()
        XCTAssertEqual(store.todayEntries.count, 1)

        current = date(2027, 1, 1, 8, 0)
        store.rolloverIfNeeded()
        XCTAssertTrue(store.todayEntries.isEmpty)
        XCTAssertEqual(store.historyDays.first?.id, "2026-12-31")
        XCTAssertEqual(store.historyDays.first?.entries.first?.text, "Late note")
    }

    private func date(_ year: Int, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int) -> Date {
        Calendar.current.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute)) ?? Date()
    }
}
