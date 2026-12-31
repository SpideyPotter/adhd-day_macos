import Foundation
import UserNotifications

@MainActor
enum ReminderScheduler {
    static func requestPermissionIfNeeded() async -> Bool {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional:
            return true
        case .denied:
            return false
        default:
            return (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        }
    }

    static func reschedule(store: JournalStore) async {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()

        let settings = store.settings
        let anyEnabled = settings.remindStart || settings.remindEnd || settings.remindIntervalOn
        guard anyEnabled else { return }
        guard await requestPermissionIfNeeded() else { return }

        let calendar = Calendar.current
        let now = Date()

        if settings.remindStart, store.todayEntries.isEmpty {
            if let date = calendar.date(bySettingHour: settings.dayStart, minute: 0, second: 0, of: now), date > now {
                await schedule(
                    id: "daynote.start",
                    title: "Start of day",
                    body: "Pause, and note how you start.",
                    date: date
                )
            }
        }

        if settings.remindEnd {
            if let date = calendar.date(bySettingHour: settings.dayEnd, minute: 0, second: 0, of: now), date > now {
                await schedule(
                    id: "daynote.end",
                    title: "End of day",
                    body: "Look back at how the day unfolded.",
                    date: date
                )
            }
        }

        if settings.remindIntervalOn {
            let last = store.todayEntries.map(\.timestamp).max() ?? now
            let fire = last.addingTimeInterval(TimeInterval(settings.remindAfter.minutes * 60))
            if fire > now {
                await schedule(
                    id: "daynote.interval",
                    title: "Time to check in",
                    body: "A quiet line about this moment is enough.",
                    date: fire
                )
            }
        }
    }

    private static func schedule(id: String, title: String, body: String, date: Date) async {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        let comps = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        try? await UNUserNotificationCenter.current().add(request)
    }
}
