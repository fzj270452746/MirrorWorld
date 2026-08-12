import Foundation

extension Date {
    var mirrorDayKey: String {
        formatted(.dateTime.year().month(.twoDigits).day(.twoDigits))
    }

    var mirrorShortDate: String {
        formatted(date: .abbreviated, time: .omitted)
    }

    var mirrorShortTime: String {
        formatted(date: .omitted, time: .shortened)
    }

    func mirrorRelativeString(reference: Date = Date(), calendar: Calendar = .current) -> String {
        let seconds = Int(reference.timeIntervalSince(self))
        if seconds < 60 { return "Just now" }
        if seconds < 3_600 { return "\(seconds / 60)m ago" }
        if seconds < 86_400 { return "\(seconds / 3_600)h ago" }
        if let days = calendar.dateComponents([.day], from: self, to: reference).day, days < 7 {
            return "\(days)d ago"
        }
        return mirrorShortDate
    }

    func mirrorStartOfDay(calendar: Calendar = .current) -> Date {
        calendar.startOfDay(for: self)
    }

    func mirrorAddingDays(_ days: Int, calendar: Calendar = .current) -> Date? {
        calendar.date(byAdding: .day, value: days, to: self)
    }

    static func mirrorDaysBetween(_ start: Date, _ end: Date, calendar: Calendar = .current) -> Int {
        calendar.dateComponents([.day], from: start.mirrorStartOfDay(calendar: calendar), to: end.mirrorStartOfDay(calendar: calendar)).day ?? 0
    }
}
