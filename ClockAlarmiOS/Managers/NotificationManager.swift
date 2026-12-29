import Foundation
import UserNotifications

final class NotificationManager {
    static let shared = NotificationManager()
    static let alarmCategoryID = "CLOCK_ALARM_CATEGORY"
    static let alarmNoSnoozeCategoryID = "CLOCK_ALARM_NO_SNOOZE_CATEGORY"
    static let snoozeActionID = "CLOCK_SNOOZE_ACTION"
    static let stopActionID = "CLOCK_STOP_ACTION"
    static let timerNotificationID = "CLOCK_COUNTDOWN_TIMER"

    private let center = UNUserNotificationCenter.current()

    private init() {}

    func requestPermission() {
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error = error {
                print("Notification permission error: \(error.localizedDescription)")
            } else {
                print("Notification permission granted: \(granted)")
            }
        }
    }

    func configureCategories() {
        let snooze = UNNotificationAction(
            identifier: Self.snoozeActionID,
            title: "غفوة (9 دقائق)",
            options: []
        )
        let stop = UNNotificationAction(
            identifier: Self.stopActionID,
            title: "إيقاف",
            options: [.destructive]
        )
        let withSnooze = UNNotificationCategory(
            identifier: Self.alarmCategoryID,
            actions: [snooze, stop],
            intentIdentifiers: [],
            options: [.customDismissAction]
        )
        let withoutSnooze = UNNotificationCategory(
            identifier: Self.alarmNoSnoozeCategoryID,
            actions: [stop],
            intentIdentifiers: [],
            options: [.customDismissAction]
        )
        center.setNotificationCategories([withSnooze, withoutSnooze])
    }

    func scheduleAlarm(_ alarm: AlarmItem) {
        cancelAlarm(alarm)
        guard alarm.isEnabled else { return }

        let content = UNMutableNotificationContent()
        content.title = alarm.label.isEmpty ? "المنبه" : alarm.label
        content.body = "الساعة الآن \(alarm.formattedTime) \(alarm.periodText)"
        content.categoryIdentifier = alarm.snoozeEnabled ? Self.alarmCategoryID : Self.alarmNoSnoozeCategoryID
        if #available(iOS 15.0, *) {
            content.interruptionLevel = .timeSensitive
        }
        if let fileName = alarm.sound.soundFileName,
           Bundle.main.url(forResource: (fileName as NSString).deletingPathExtension,
                           withExtension: (fileName as NSString).pathExtension) != nil {
            content.sound = UNNotificationSound(named: UNNotificationSoundName(rawValue: fileName))
        } else {
            content.sound = .default
        }

        if alarm.repeatDays.isEmpty {
            var comps = DateComponents()
            comps.hour = alarm.hour
            comps.minute = alarm.minute
            let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
            let req = UNNotificationRequest(
                identifier: "alarm-\(alarm.id.uuidString)-once",
                content: content,
                trigger: trigger
            )
            center.add(req)
        } else {
            for day in alarm.repeatDays {
                var comps = DateComponents()
                comps.weekday = day.rawValue
                comps.hour = alarm.hour
                comps.minute = alarm.minute
                let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
                let req = UNNotificationRequest(
                    identifier: "alarm-\(alarm.id.uuidString)-\(day.rawValue)",
                    content: content,
                    trigger: trigger
                )
                center.add(req)
            }
        }
    }

    func cancelAlarm(_ alarm: AlarmItem) {
        var ids = ["alarm-\(alarm.id.uuidString)-once"]
        ids.append(contentsOf: Weekday.allCases.map { "alarm-\(alarm.id.uuidString)-\($0.rawValue)" })
        center.removePendingNotificationRequests(withIdentifiers: ids)
    }

    func scheduleSnooze(title: String, body: String, minutes: Int = 9) {
        let content = UNMutableNotificationContent()
        content.title = "\(title) (غفوة)"
        content.body = body
        content.sound = .default
        content.categoryIdentifier = Self.alarmCategoryID

        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: TimeInterval(minutes * 60),
            repeats: false
        )
        let req = UNNotificationRequest(
            identifier: "snooze-\(UUID().uuidString)",
            content: content,
            trigger: trigger
        )
        center.add(req)
    }

    func scheduleTimerNotification(seconds: TimeInterval) {
        cancelTimerNotification()
        guard seconds > 0 else { return }

        let content = UNMutableNotificationContent()
        content.title = "المؤقت"
        content.body = "انتهى الوقت المحدد!"
        content.sound = .default
        if #available(iOS 15.0, *) {
            content.interruptionLevel = .timeSensitive
        }
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: false)
        let req = UNNotificationRequest(
            identifier: Self.timerNotificationID,
            content: content,
            trigger: trigger
        )
        center.add(req)
    }

    func cancelTimerNotification() {
        center.removePendingNotificationRequests(withIdentifiers: [Self.timerNotificationID])
    }
}
