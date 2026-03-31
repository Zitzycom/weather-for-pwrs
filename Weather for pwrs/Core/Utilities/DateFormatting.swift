import Foundation

enum DateFormatting {
    private static let hourFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = .current
        return formatter
    }()

    private static let dayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = .current
        return formatter
    }()

    static func hourString(from date: Date, timeZone: TimeZone) -> String {
        hourFormatter.timeZone = timeZone
        hourFormatter.dateFormat = DateFormatter.dateFormat(fromTemplate: "Hm", options: 0, locale: hourFormatter.locale)
        return hourFormatter.string(from: date)
    }

    static func dayString(from date: Date, timeZone: TimeZone) -> String {
        dayFormatter.timeZone = timeZone
        dayFormatter.dateFormat = DateFormatter.dateFormat(fromTemplate: "dMMM", options: 0, locale: dayFormatter.locale)
        return dayFormatter.string(from: date)
    }
}
