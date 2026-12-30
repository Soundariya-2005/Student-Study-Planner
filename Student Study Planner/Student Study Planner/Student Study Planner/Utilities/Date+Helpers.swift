import Foundation

extension Date {
    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }

    var isToday: Bool {
        Calendar.current.isDateInToday(self)
    }

    var isTomorrow: Bool {
        Calendar.current.isDateInTomorrow(self)
    }

    var isPastDue: Bool {
        self < Date()
    }

    func daysFromToday(calendar: Calendar = .current) -> Int {
        let today = calendar.startOfDay(for: Date())
        let target = calendar.startOfDay(for: self)
        return calendar.dateComponents([.day], from: today, to: target).day ?? 0
    }

    var relativeDayLabel: String {
        let days = daysFromToday()
        switch days {
        case ..<0:
            let absDays = abs(days)
            return absDays == 1 ? "Yesterday" : "\(absDays)d ago"
        case 0:
            return "Today"
        case 1:
            return "Tomorrow"
        case 2...6:
            return formatted(.dateTime.weekday(.wide))
        default:
            return formatted(.dateTime.month(.abbreviated).day())
        }
    }

    var shortTimeLabel: String {
        formatted(date: .omitted, time: .shortened)
    }

    var countdownBadge: String {
        let days = daysFromToday()
        if days < 0 { return "Completed" }
        if days == 0 { return "Today" }
        if days == 1 { return "Tomorrow" }
        return "In \(days) days"
    }
}
