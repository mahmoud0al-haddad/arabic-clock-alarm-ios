import SwiftUI
import UserNotifications

@main
struct ClockAlarmApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var alarmStore = AlarmStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(alarmStore)
                .environment(\.layoutDirection, .rightToLeft)
                .environment(\.locale, Locale(identifier: "ar_SA"))
                .preferredColorScheme(.dark)
                .tint(Color.orange)
                .onAppear {
                    NotificationManager.shared.requestPermission()
                    NotificationManager.shared.configureCategories()
                    alarmStore.syncAllNotifications()
                }
        }
    }
}

final class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        return true
    }

    /// إظهار التنبيه وتشغيل الصوت حتى لو كان التطبيق مفتوحاً في المقدمة
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound, .list])
    }

    /// التعامل مع زر الغفوة (9 دقائق) وزر الإيقاف من إشعار المنبه
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        if response.actionIdentifier == NotificationManager.snoozeActionID {
            let content = response.notification.request.content
            NotificationManager.shared.scheduleSnooze(
                title: content.title,
                body: content.body,
                minutes: 9
            )
        }
        completionHandler()
    }
}
