//
//  TimeTextFormatter.swift
//  MossClientUI
//

import Foundation

public class TimeTextFormatter {
    /// Return message time format string
    /// - Parameter time: Date
    /// - Returns: String
    public class func messageTimeText(time: Date) -> String {
        let now = Date.now
        let locale = Locale(identifier: ClientUIEnvironment.languageCodeProvider())
        formatter.locale = locale
        // Check if the date is within today
        if calendar.isDateInToday(time) {
            formatter.timeStyle = .short
            return formatter.string(from: time)
        }
        // Check if the date is within this year
        if calendar.isDate(time, equalTo: now, toGranularity: .year) {
            formatter.dateFormat = DateFormatter.dateFormat(fromTemplate: "MMMd", options: 0, locale: locale)
            return formatter.string(from: time)
        }
        // For dates before this year
        formatter.dateFormat = DateFormatter.dateFormat(fromTemplate: "yyyyMMMd", options: 0, locale: locale)
        return formatter.string(from: time)
    }

    public class func normalTimeText(time: Date) -> String {
        formatter.dateFormat = "yyyy-MM-dd HH:mm"
        return formatter.string(from: time)
    }

    public class func normalSecondTimeText(time: Date) -> String {
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        return formatter.string(from: time)
    }
}

private extension TimeTextFormatter {
    static var formatter = DateFormatter()
    static var calendar = Calendar.current
}
