import Foundation

enum DaynoteFormat {
    static let time: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "HH:mm"
        return formatter
    }()

    static let fullDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US")
        formatter.dateFormat = "EEEE, d MMMM, yyyy"
        return formatter
    }()

    static let shortDay: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US")
        formatter.dateFormat = "EEEE d"
        return formatter
    }()

    static let monthYear: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US")
        formatter.dateFormat = "MMMM yyyy"
        return formatter
    }()

    static let compactDay: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US")
        formatter.dateFormat = "d MMMM yyyy"
        return formatter
    }()

    static let dayID: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    static func dayID(for date: Date) -> String {
        dayID.string(from: date)
    }

    static func date(fromDayID id: String) -> Date? {
        dayID.date(from: id)
    }

    static func minutesLabel(_ minutes: Int) -> String {
        String(format: "%02d:%02d", minutes / 60, minutes % 60)
    }

    static func hourLabel(_ hour: Int) -> String {
        String(format: "%02d:00", hour)
    }
}

enum MoodTimeline {
    static func segments(from entries: [CheckIn], fallbackEndMin: Int) -> [MoodSegment] {
        let sorted = entries.sorted { $0.minutesFromMidnight < $1.minutesFromMidnight }
        guard !sorted.isEmpty else { return [] }
        return sorted.enumerated().map { index, entry in
            let start = entry.minutesFromMidnight
            let end: Int
            if index + 1 < sorted.count {
                end = max(start + 1, sorted[index + 1].minutesFromMidnight)
            } else {
                end = max(start + 24, fallbackEndMin)
            }
            return MoodSegment(
                id: entry.id,
                startMin: start,
                endMin: end,
                mood: entry.mood,
                note: entry.text
            )
        }
    }
}

enum MarkdownExport {
    static func build(today: [CheckIn], todayDate: Date, history: [JournalDay]) -> String {
        var lines = ["# Daynote Journal Export", ""]
        if !today.isEmpty {
            lines.append("## \(DaynoteFormat.fullDate.string(from: todayDate))")
            for entry in today.sorted(by: { $0.timestamp < $1.timestamp }) {
                lines.append("- **\(entry.timeLabel)** (\(entry.mood.label)) — \(entry.text)")
            }
            lines.append("")
        }
        for day in history.sorted(by: { $0.date > $1.date }) {
            lines.append("## \(day.dateLabel)")
            for entry in day.entries.sorted(by: { $0.timestamp < $1.timestamp }) {
                lines.append("- **\(entry.timeLabel)** (\(entry.mood.label)) — \(entry.text)")
            }
            lines.append("")
        }
        return lines.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
