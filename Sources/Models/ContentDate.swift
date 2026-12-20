import Foundation

enum ContentDate {
    static func parse(_ value: String) throws -> Date {
        let value = value.trimmingCharacters(in: .whitespacesAndNewlines)
        let iso8601 = ISO8601DateFormatter()
        iso8601.timeZone = SiteConstants.timeZone

        iso8601.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = iso8601.date(from: value) {
            return date
        }

        iso8601.formatOptions = [.withInternetDateTime]
        if let date = iso8601.date(from: value) {
            return date
        }

        // Darwin needs the explicit colon option for offsets such as +01:00.
        iso8601.formatOptions = [
            .withInternetDateTime,
            .withFractionalSeconds,
            .withColonSeparatorInTimeZone
        ]
        if let date = iso8601.date(from: value) {
            return date
        }

        iso8601.formatOptions = [.withInternetDateTime, .withColonSeparatorInTimeZone]
        if let date = iso8601.date(from: value) {
            return date
        }

        for format in ["yyyy-MM-dd HH:mm:ss", "yyyy-MM-dd HH:mm", "yyyy-MM-dd"] {
            let formatter = makeFormatter(format: format)
            if let date = formatter.date(from: value) {
                return date
            }
        }

        throw ContentBuildError.invalidDate(value)
    }

    /// Ignite 0.7.2 accepts these timezone-free formats in article front matter.
    static func igniteString(from date: Date) -> String {
        makeFormatter(format: "yyyy-MM-dd HH:mm:ss").string(from: date)
    }

    static func iso8601String(from date: Date) -> String {
        makeFormatter(format: "yyyy-MM-dd'T'HH:mm:ssxxx").string(from: date)
    }

    static func pathString(from date: Date) -> String {
        makeFormatter(format: "yyyy/MM/dd").string(from: date)
    }

    static func displayString(from date: Date) -> String {
        makeFormatter(format: "MMM d, yyyy").string(from: date)
    }

    private static func makeFormatter(format: String) -> DateFormatter {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.timeZone = SiteConstants.timeZone
        formatter.isLenient = false
        formatter.dateFormat = format
        return formatter
    }
}
