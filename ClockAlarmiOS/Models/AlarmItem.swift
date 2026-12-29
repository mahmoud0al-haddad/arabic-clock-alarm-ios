import Foundation

/// أيام الأسبوع بنظام Apple Calendar (1 = الأحد ... 7 = السبت)
enum Weekday: Int, CaseIterable, Codable, Identifiable {
    case saturday = 7
    case sunday = 1
    case monday = 2
    case tuesday = 3
    case wednesday = 4
    case thursday = 5
    case friday = 6

    var id: Int { rawValue }

    var shortName: String {
        switch self {
        case .saturday: return "س"
        case .sunday: return "ح"
        case .monday: return "ن"
        case .tuesday: return "ث"
        case .wednesday: return "ر"
        case .thursday: return "خ"
        case .friday: return "ج"
        }
    }

    var fullName: String {
        switch self {
        case .saturday: return "السبت"
        case .sunday: return "الأحد"
        case .monday: return "الاثنين"
        case .tuesday: return "الثلاثاء"
        case .wednesday: return "الأربعاء"
        case .thursday: return "الخميس"
        case .friday: return "الجمعة"
        }
    }
}

enum AlarmSound: String, CaseIterable, Codable, Identifiable {
    case defaultTone = "افتراضي"
    case radar = "رادار"
    case gentle = "ناعم"
    case morningBell = "جرس صباحي"

    var id: String { rawValue }

    /// ضع ملفات .caf في حزمة التطبيق إذا أردت نغمات مخصصة
    var soundFileName: String? {
        switch self {
        case .defaultTone: return nil
        case .radar: return "radar.caf"
        case .gentle: return "gentle.caf"
        case .morningBell: return "morning_bell.caf"
        }
    }
}

struct AlarmItem: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var hour: Int
    var minute: Int
    var label: String
    var repeatDays: Set<Weekday>
    var isEnabled: Bool
    var snoozeEnabled: Bool
    var sound: AlarmSound

    var formattedTime: String {
        let h12 = hour % 12 == 0 ? 12 : hour % 12
        return String(format: "%02d:%02d", h12, minute)
    }

    var periodText: String {
        hour >= 12 ? "م" : "ص"
    }

    var repeatSummary: String {
        if repeatDays.isEmpty { return "مرة واحدة" }
        if repeatDays.count == 7 { return "كل يوم" }
        let workdays: Set<Weekday> = [.sunday, .monday, .tuesday, .wednesday, .thursday]
        if repeatDays == workdays { return "أيام العمل" }
        let weekend: Set<Weekday> = [.friday, .saturday]
        if repeatDays == weekend { return "عطلة نهاية الأسبوع" }
        return Weekday.allCases
            .filter { repeatDays.contains($0) }
            .map(\.fullName)
            .joined(separator: "، ")
    }

    var dateValue: Date {
        get {
            var comps = Calendar.current.dateComponents([.year, .month, .day], from: Date())
            comps.hour = hour
            comps.minute = minute
            return Calendar.current.date(from: comps) ?? Date()
        }
        set {
            let comps = Calendar.current.dateComponents([.hour, .minute], from: newValue)
            hour = comps.hour ?? 7
            minute = comps.minute ?? 0
        }
    }

    var sortMinutes: Int { hour * 60 + minute }
}

struct WorldCity: Identifiable, Codable, Hashable {
    var id: String { timeZoneIdentifier + "-" + arabicName }
    let arabicName: String
    let timeZoneIdentifier: String

    var timeZone: TimeZone {
        TimeZone(identifier: timeZoneIdentifier) ?? .current
    }

    static let catalog: [WorldCity] = [
        WorldCity(arabicName: "الرياض", timeZoneIdentifier: "Asia/Riyadh"),
        WorldCity(arabicName: "مكة المكرمة", timeZoneIdentifier: "Asia/Riyadh"),
        WorldCity(arabicName: "جدة", timeZoneIdentifier: "Asia/Riyadh"),
        WorldCity(arabicName: "دبي", timeZoneIdentifier: "Asia/Dubai"),
        WorldCity(arabicName: "الكويت", timeZoneIdentifier: "Asia/Kuwait"),
        WorldCity(arabicName: "الدوحة", timeZoneIdentifier: "Asia/Qatar"),
        WorldCity(arabicName: "القاهرة", timeZoneIdentifier: "Africa/Cairo"),
        WorldCity(arabicName: "عمّان", timeZoneIdentifier: "Asia/Amman"),
        WorldCity(arabicName: "إسطنبول", timeZoneIdentifier: "Europe/Istanbul"),
        WorldCity(arabicName: "لندن", timeZoneIdentifier: "Europe/London"),
        WorldCity(arabicName: "باريس", timeZoneIdentifier: "Europe/Paris"),
        WorldCity(arabicName: "نيويورك", timeZoneIdentifier: "America/New_York"),
        WorldCity(arabicName: "لوس أنجلوس", timeZoneIdentifier: "America/Los_Angeles"),
        WorldCity(arabicName: "طوكيو", timeZoneIdentifier: "Asia/Tokyo"),
        WorldCity(arabicName: "سنغافورة", timeZoneIdentifier: "Asia/Singapore")
    ]
}
