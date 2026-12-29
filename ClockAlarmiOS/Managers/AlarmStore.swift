import Foundation
import SwiftUI

final class AlarmStore: ObservableObject {
    @Published var alarms: [AlarmItem] = [] {
        didSet { saveAlarms() }
    }
    @Published var worldCities: [WorldCity] = [] {
        didSet { saveCities() }
    }

    private let alarmsKey = "clock_alarm_items_v1"
    private let citiesKey = "clock_world_cities_v1"

    init() {
        loadAlarms()
        loadCities()
    }

    // MARK: - Alarms CRUD

    func add(_ alarm: AlarmItem) {
        alarms.append(alarm)
        sortAlarms()
        NotificationManager.shared.scheduleAlarm(alarm)
    }

    func update(_ alarm: AlarmItem) {
        guard let idx = alarms.firstIndex(where: { $0.id == alarm.id }) else { return }
        alarms[idx] = alarm
        sortAlarms()
        NotificationManager.shared.scheduleAlarm(alarm)
    }

    func toggle(_ alarm: AlarmItem) {
        guard let idx = alarms.firstIndex(where: { $0.id == alarm.id }) else { return }
        alarms[idx].isEnabled.toggle()
        NotificationManager.shared.scheduleAlarm(alarms[idx])
    }

    func delete(at offsets: IndexSet) {
        for index in offsets {
            NotificationManager.shared.cancelAlarm(alarms[index])
        }
        alarms.remove(atOffsets: offsets)
    }

    func delete(_ alarm: AlarmItem) {
        NotificationManager.shared.cancelAlarm(alarm)
        alarms.removeAll { $0.id == alarm.id }
    }

    func syncAllNotifications() {
        for alarm in alarms {
            NotificationManager.shared.scheduleAlarm(alarm)
        }
    }

    private func sortAlarms() {
        alarms.sort { $0.sortMinutes < $1.sortMinutes }
    }

    // MARK: - World Cities

    func addCity(_ city: WorldCity) {
        guard !worldCities.contains(city) else { return }
        worldCities.append(city)
    }

    func deleteCities(at offsets: IndexSet) {
        worldCities.remove(atOffsets: offsets)
    }

    // MARK: - Persistence

    private func loadAlarms() {
        if let data = UserDefaults.standard.data(forKey: alarmsKey),
           let decoded = try? JSONDecoder().decode([AlarmItem].self, from: data) {
            alarms = decoded
            sortAlarms()
            return
        }
        alarms = [
            AlarmItem(hour: 5, minute: 15, label: "صلاة الفجر", repeatDays: Set(Weekday.allCases), isEnabled: true, snoozeEnabled: true, sound: .morningBell),
            AlarmItem(hour: 7, minute: 0, label: "العمل / الدوام", repeatDays: [.sunday, .monday, .tuesday, .wednesday, .thursday], isEnabled: true, snoozeEnabled: true, sound: .radar),
            AlarmItem(hour: 17, minute: 30, label: "النادي الرياضي", repeatDays: [.saturday, .monday, .wednesday], isEnabled: false, snoozeEnabled: false, sound: .gentle)
        ]
    }

    private func saveAlarms() {
        if let data = try? JSONEncoder().encode(alarms) {
            UserDefaults.standard.set(data, forKey: alarmsKey)
        }
    }

    private func loadCities() {
        if let data = UserDefaults.standard.data(forKey: citiesKey),
           let decoded = try? JSONDecoder().decode([WorldCity].self, from: data) {
            worldCities = decoded
            return
        }
        worldCities = [
            WorldCity(arabicName: "الرياض", timeZoneIdentifier: "Asia/Riyadh"),
            WorldCity(arabicName: "دبي", timeZoneIdentifier: "Asia/Dubai"),
            WorldCity(arabicName: "القاهرة", timeZoneIdentifier: "Africa/Cairo"),
            WorldCity(arabicName: "لندن", timeZoneIdentifier: "Europe/London"),
            WorldCity(arabicName: "طوكيو", timeZoneIdentifier: "Asia/Tokyo")
        ]
    }

    private func saveCities() {
        if let data = try? JSONEncoder().encode(worldCities) {
            UserDefaults.standard.set(data, forKey: citiesKey)
        }
    }
}
