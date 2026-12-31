import Foundation

struct CheckIn: Identifiable, Codable, Equatable, Hashable {
    var id: UUID
    var timestamp: Date
    var mood: Mood
    var text: String

    init(id: UUID = UUID(), timestamp: Date = Date(), mood: Mood, text: String) {
        self.id = id
        self.timestamp = timestamp
        self.mood = mood
        self.text = text
    }

    var timeLabel: String {
        DaynoteFormat.time.string(from: timestamp)
    }

    var minutesFromMidnight: Int {
        let comps = Calendar.current.dateComponents([.hour, .minute], from: timestamp)
        return (comps.hour ?? 0) * 60 + (comps.minute ?? 0)
    }
}

struct JournalDay: Identifiable, Codable, Equatable, Hashable {
    var id: String
    var date: Date
    var entries: [CheckIn]

    var dateLabel: String { DaynoteFormat.fullDate.string(from: date) }
    var shortTitle: String { DaynoteFormat.shortDay.string(from: date) }
    var monthLabel: String { DaynoteFormat.monthYear.string(from: date) }
}

enum AppearanceMode: String, Codable, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var label: String {
        switch self {
        case .system: return "System"
        case .light: return "Light"
        case .dark: return "Dark"
        }
    }
}

enum ThemeID: String, Codable, CaseIterable, Identifiable {
    case paper
    case sage
    case dusk
    case ocean
    case blush

    var id: String { rawValue }

    var label: String {
        switch self {
        case .paper: return "Paper"
        case .sage: return "Sage"
        case .dusk: return "Dusk"
        case .ocean: return "Ocean"
        case .blush: return "Blush"
        }
    }
}

enum ReminderInterval: String, Codable, CaseIterable, Identifiable {
    case thirtyMinutes = "30 min"
    case oneHour = "1 h"
    case ninetyMinutes = "1 h 30"
    case twoHours = "2 h"
    case threeHours = "3 h"

    var id: String { rawValue }

    var minutes: Int {
        switch self {
        case .thirtyMinutes: return 30
        case .oneHour: return 60
        case .ninetyMinutes: return 90
        case .twoHours: return 120
        case .threeHours: return 180
        }
    }
}

enum SidebarDestination: String, CaseIterable, Identifiable, Hashable {
    case today
    case review
    case history
    case settings

    var id: String { rawValue }

    var title: String {
        switch self {
        case .today: return "Today"
        case .review: return "Review"
        case .history: return "History"
        case .settings: return "Settings"
        }
    }

    var symbol: String {
        switch self {
        case .today: return "sun.max"
        case .review: return "sunrise"
        case .history: return "calendar"
        case .settings: return "slider.horizontal.3"
        }
    }
}

struct MoodSegment: Identifiable, Equatable {
    var id: UUID
    var startMin: Int
    var endMin: Int
    var mood: Mood
    var note: String
}

struct JournalSnapshot: Codable {
    var currentDayID: String
    var todayEntries: [CheckIn]
    var historyDays: [JournalDay]
    var settings: AppSettings
    var didSeedSampleHistory: Bool
}

struct AppSettings: Codable, Equatable {
    var appearance: AppearanceMode
    var theme: ThemeID
    var dayStart: Int
    var dayEnd: Int
    var remindStart: Bool
    var remindEnd: Bool
    var remindIntervalOn: Bool
    var remindAfter: ReminderInterval

    static let `default` = AppSettings(
        appearance: .light,
        theme: .paper,
        dayStart: 10,
        dayEnd: 23,
        remindStart: false,
        remindEnd: false,
        remindIntervalOn: false,
        remindAfter: .ninetyMinutes
    )
}
